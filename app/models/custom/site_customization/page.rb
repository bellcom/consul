# frozen_string_literal: true

load Rails.root.join("app", "models", "site_customization", "page.rb")

class SiteCustomization::Page < ApplicationRecord
  translates :steps_heading, :tally_heading, :tally_body, :tally_hint, touch: true

  has_many :steps, -> { order(:position, :id) },
           class_name: "SiteCustomization::PageStep",
           dependent: :destroy,
           inverse_of: :page

  has_many :questions, -> { order(:position, :id) },
           class_name: "SiteCustomization::PageQuestion",
           dependent: :destroy,
           inverse_of: :page

  has_many :examples, -> { order(:position, :id) },
           class_name: "SiteCustomization::PageExample",
           dependent: :destroy,
           inverse_of: :page

  accepts_nested_attributes_for :steps, allow_destroy: true, reject_if: :blank_step?
  accepts_nested_attributes_for :questions, allow_destroy: true, reject_if: :blank_question?
  accepts_nested_attributes_for :examples, allow_destroy: true, reject_if: :blank_example?

  def faq?
    slug == "faq"
  end

  def vote_guide?
    slug == "afstemning"
  end

  def blank_step?(attributes)
    blank_nested_translation?(attributes, "title")
  end

  def blank_question?(attributes)
    blank_nested_translation?(attributes, "question")
  end

  def blank_example?(attributes)
    blank_nested_translation?(attributes, "title")
  end

  private

    def blank_nested_translation?(attributes, field)
      return false if ActiveModel::Type::Boolean.new.cast(attributes["_destroy"] || attributes[:_destroy])
      return false if attributes["id"].present? || attributes[:id].present?

      translations = attributes["translations_attributes"] || attributes[:translations_attributes] || {}
      Array(translations.try(:values) || translations).all? do |translation|
        translation[field].blank? && translation[field.to_sym].blank?
      end
    end
end
