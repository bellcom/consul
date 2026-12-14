# frozen_string_literal: true

class SiteCustomization::PageExample < ApplicationRecord
  translates :title, :votes, :price, :remainder, touch: true
  include Globalizable

  belongs_to :page, class_name: "SiteCustomization::Page",
                    foreign_key: :site_customization_page_id,
                    inverse_of: :examples

  validates :page, presence: true
  validates_translation :title, presence: true

  before_create :assign_position

  private

    def assign_position
      return if position.present? && position.positive?

      self.position = (page.examples.maximum(:position) || 0) + 1
    end
end
