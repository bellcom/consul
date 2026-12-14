# frozen_string_literal: true

load Rails.root.join("app", "controllers", "admin", "budgets_controller.rb")

class Admin::BudgetsController < Admin::BaseController
  module BudgetMapParameters
    private

      def allowed_params
        super + [
          :map_latitude,
          :map_longitude,
          :map_zoom,
          involvements_attributes: [
            :id, :icon, :position, :_destroy,
            translation_params(Budget::Involvement)
          ]
        ]
      end
  end

  prepend BudgetMapParameters unless ancestors.include?(BudgetMapParameters)
end
