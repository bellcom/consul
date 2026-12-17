load Rails.root.join("app", "controllers", "welcome_controller.rb")

class WelcomeController
  alias_method :consul_index, :index

  def index
    consul_index

    published_budgets = Budget.published.order(created_at: :desc)
    @active_budgets = published_budgets.open.limit(2)
    @previous_budgets = published_budgets.finished
  end
end
