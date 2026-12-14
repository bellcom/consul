# frozen_string_literal: true

load Rails.root.join("app", "models", "budget.rb")

class Budget < ApplicationRecord
  CUSTOM_CURRENCY_SYMBOLS = %w[kr. € $ £ ¥].freeze

  translates :involvement_next_label, :involvement_next_title, :involvement_next_text,
             :involvement_next_link_text, :involvement_next_link_url,
             touch: true

  has_many :involvements, -> { order(:position, :id) },
           class_name: "Budget::Involvement",
           dependent: :destroy,
           inverse_of: :budget

  accepts_nested_attributes_for :involvements, allow_destroy: true, reject_if: :blank_involvement?

  validates_translation :involvement_next_link_url,
                        presence: true,
                        unless: -> { involvement_next_link_text.blank? }

  def blank_involvement?(attributes)
    return false if ActiveModel::Type::Boolean.new.cast(attributes["_destroy"] || attributes[:_destroy])
    return false if attributes["id"].present? || attributes[:id].present?

    translations = attributes["translations_attributes"] || attributes[:translations_attributes] || {}
    Array(translations.try(:values) || translations).all? do |translation|
      translation["title"].blank? && translation[:title].blank?
    end
  end

  def map_latitude
    return Setting["map.latitude"] if self[:map_latitude].nil?

    self[:map_latitude]
  end

  def map_longitude
    return Setting["map.longitude"] if self[:map_longitude].nil?

    self[:map_longitude]
  end

  def map_zoom
    return Setting["map.zoom"] if self[:map_zoom].nil?

    self[:map_zoom]
  end
end
