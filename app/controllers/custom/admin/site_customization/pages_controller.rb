# frozen_string_literal: true

load Rails.root.join("app", "controllers", "admin", "site_customization", "pages_controller.rb")

class Admin::SiteCustomization::PagesController < Admin::SiteCustomization::BaseController
  module FaqParameters
    private

      def allowed_params
        super + [
          steps_attributes: [
            :id, :position, :highlighted, :image_width, :screenshot, :_destroy,
            translation_params(SiteCustomization::PageStep)
          ],
          questions_attributes: [
            :id, :position, :_destroy,
            translation_params(SiteCustomization::PageQuestion)
          ],
          examples_attributes: [
            :id, :position, :number, :funded, :_destroy,
            translation_params(SiteCustomization::PageExample)
          ]
        ]
      end
  end

  prepend FaqParameters unless ancestors.include?(FaqParameters)
end
