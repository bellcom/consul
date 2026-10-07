load Rails.root.join("app", "controllers", "budgets_controller.rb")

class BudgetsController
  skip_before_action :load_current_budget, only: :index

  def index
    @budgets = @budgets.published.order(created_at: :desc).page(params[:page])
  end
end
