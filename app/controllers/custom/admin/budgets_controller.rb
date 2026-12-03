# frozen_string_literal: true

require_dependency Rails.root.join(
  "app",
  "controllers",
  "admin",
  "budgets_controller"
).to_s

class Admin::BudgetsController < Admin::BaseController
  module BudgetMapParameters
    private

      def allowed_params
        super + [
          :map_latitude,
          :map_longitude,
          :map_zoom
        ]
      end
  end

  prepend BudgetMapParameters unless ancestors.include?(BudgetMapParameters)
end
