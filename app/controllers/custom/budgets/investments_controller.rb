load Rails.root.join("app", "controllers", "budgets", "investments_controller.rb")

class Budgets::InvestmentsController
  before_action :show_all_investments_when_requested, only: :index

  private

    def set_default_investment_filter
      if @budget&.balloting?
        params[:filter] = "selected"
      else
        params[:filter] ||= "all"
      end
    end

    def show_all_investments_when_requested
      return if @budget&.balloting?

      @current_filter = nil if params[:filter].blank? || params[:filter] == "all"
    end
end
