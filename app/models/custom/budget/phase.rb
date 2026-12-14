# frozen_string_literal: true

load Rails.root.join("app", "models", "budget", "phase.rb")

class Budget::Phase
  translates :secondary_link_text, :secondary_link_url, touch: true

  validates_translation :secondary_link_url,
                        presence: true,
                        unless: -> { secondary_link_text.blank? }
end
