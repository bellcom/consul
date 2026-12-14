# frozen_string_literal: true

class Budget
  class Involvement < ApplicationRecord
    ICONS = %w[information meeting workshop].freeze

    translates :title, :description, :date_label, touch: true
    include Globalizable

    belongs_to :budget, inverse_of: :involvements

    validates :budget, presence: true
    validates :icon, inclusion: { in: ICONS }, allow_blank: true
    validates_translation :title, presence: true

    before_create :assign_position

    private

      def assign_position
        return if position.present? && position.positive?

        self.position = (budget.involvements.maximum(:position) || 0) + 1
      end
  end
end