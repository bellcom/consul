# frozen_string_literal: true

require "cgi"
require "net/http"
require "openssl"

module Serviceplatformen
  class CprLookup
    PATH = "/service/CPR/PersonBaseDataExtended/5"

    Result = Data.define(
      :success,
      :residence_allowed,
      :municipality_code,
      :error
    )

    def initialize(cpr)
      @cpr = cpr.to_s
      @config = Rails.application.config.x.serviceplatformen
    end

    def call
      return result(false, false, nil, "disabled") unless @config.enabled

      validate_configuration!

      response = perform_request

      unless response.is_a?(Net::HTTPSuccess)
        Rails.logger.error(
          "Serviceplatformen returned HTTP #{response.code}"
        )

        return result(
          false,
          false,
          nil,
          "http_#{response.code}"
        )
      end

      parse_response(response.body)
    rescue StandardError => e
      Rails.logger.error(
        "Serviceplatformen lookup failed: #{e.class}: #{e.message}"
      )

      result(
        false,
        false,
        nil,
        e.class.name
      )
    end

    private

      def perform_request
        cert = OpenSSL::X509::Certificate.new(
          File.read(@config.cert_path)
        )

        key = OpenSSL::PKey.read(
          File.read(@config.key_path)
        )

        http = Net::HTTP.new(@config.host, 443)
        http.use_ssl = true
        http.verify_mode = OpenSSL::SSL::VERIFY_PEER
        http.cert = cert
        http.key = key
        http.open_timeout = 10
        http.read_timeout = 15

        http.start do |connection|
          connection.request(request)
        end
      end

      def request
        req = Net::HTTP::Post.new(PATH)
        req.content_type = "text/xml"
        req.body = request_xml
        req
      end

      def request_xml
        <<~XML
          <?xml version="1.0" encoding="UTF-8"?>
          <soapenv:Envelope
            xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/"
            xmlns:ns="http://serviceplatformen.dk/xml/wsdl/soap11/CPR/PersonBaseDataExtended/5/"
            xmlns:ns3="http://serviceplatformen.dk/xml/schemas/InvocationContext/1/"
            xmlns:ns4="http://serviceplatformen.dk/xml/schemas/cpr/PNR/1/">
            <soapenv:Header/>
            <soapenv:Body>
              <ns:PersonLookupRequest>
                <ns3:InvocationContext>
                  <ns3:ServiceAgreementUUID>#{xml(@config.service_agreement_uuid)}</ns3:ServiceAgreementUUID>
                  <ns3:UserSystemUUID>#{xml(@config.user_system_uuid)}</ns3:UserSystemUUID>
                  <ns3:UserUUID>#{xml(@config.user_uuid)}</ns3:UserUUID>
                  <ns3:ServiceUUID>#{xml(@config.service_uuid)}</ns3:ServiceUUID>
                  <ns3:AccountingInfo>#{xml(@config.accounting_info)}</ns3:AccountingInfo>
                </ns3:InvocationContext>
                <ns4:PNR>#{xml(@cpr)}</ns4:PNR>
              </ns:PersonLookupRequest>
            </soapenv:Body>
          </soapenv:Envelope>
        XML
      end

      def parse_response(body)

        document = Nokogiri::XML(
          body,
          nil,
          "ISO-8859-1"
        ) do |config|
          config.strict.nonet
        end

        document.remove_namespaces!

        if document.at_xpath("//Fault")
          Rails.logger.error(
            "Serviceplatformen returned SOAP Fault"
          )

          return result(
            false,
            false,
            nil,
            "soap_fault"
          )
        end

        municipality =
          document.at_xpath("//kommunekode")

        unless municipality
          Rails.logger.error(
            "Serviceplatformen response did not contain kommunekode"
          )

          return result(
            false,
            false,
            nil,
            "missing_municipality"
          )
        end

        municipality_code =
          municipality.text.to_s.strip

        allowed =
          @config.allowed_municipalities.include?(
            municipality_code
          )

        result(
          true,
          allowed,
          municipality_code,
          nil
        )
      end

      def validate_configuration!
        required = {
          host: @config.host,
          cert_path: @config.cert_path,
          key_path: @config.key_path,
          service_agreement_uuid: @config.service_agreement_uuid,
          user_system_uuid: @config.user_system_uuid,
          user_uuid: @config.user_uuid,
          service_uuid: @config.service_uuid
        }

        missing =
          required.select do |_key, value|
            value.blank?
          end.keys

        return if missing.empty?

        raise ArgumentError,
              "Missing Serviceplatformen configuration: #{missing.join(", ")}"
      end

      def result(success, residence_allowed, municipality_code, error)
        Result.new(
          success: success,
          residence_allowed: residence_allowed,
          municipality_code: municipality_code,
          error: error
        )
      end

      def xml(value)
        CGI.escapeHTML(value.to_s)
      end
  end
end
