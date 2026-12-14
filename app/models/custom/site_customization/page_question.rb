# frozen_string_literal: true

class SiteCustomization::PageQuestion < ApplicationRecord
  translates :question, :answer, touch: true
  include Globalizable

  belongs_to :page, class_name: "SiteCustomization::Page",
                    foreign_key: :site_customization_page_id,
                    inverse_of: :questions

  validates :page, presence: true
  validates_translation :question, presence: true

  before_create :assign_position

  private

    def assign_position
      return if position.present? && position.positive?

      self.position = (page.questions.maximum(:position) || 0) + 1
    end
end
