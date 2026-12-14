# frozen_string_literal: true

class SiteCustomization::PageStep < ApplicationRecord
  WIDTHS = %w[wide strip narrow].freeze

  translates :title, :body, :image_alt, touch: true
  include Globalizable

  has_one_attached :screenshot

  belongs_to :page, class_name: "SiteCustomization::Page",
                    foreign_key: :site_customization_page_id,
                    inverse_of: :steps

  validates :page, presence: true
  validates :image_width, inclusion: { in: WIDTHS }, allow_blank: true
  validates_translation :title, presence: true

  before_create :assign_position

  private

    def assign_position
      return if position.present? && position.positive?

      self.position = (page.steps.maximum(:position) || 0) + 1
    end
end
