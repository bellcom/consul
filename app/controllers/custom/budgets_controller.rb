load Rails.root.join("app", "controllers", "budgets_controller.rb")

class BudgetsController
  skip_before_action :load_current_budget, only: :index

  def index
    @budget_filter = %w[open finished].include?(params[:filter]) ? params[:filter] : "all"
    @budgets = @budgets.published.includes(:headings).order(created_at: :desc)
    @budgets = @budgets.public_send(@budget_filter) unless @budget_filter == "all"
    @budget_pins = budget_map_pins(@budgets)
    @map_center = {
      latitude: Setting["map.latitude"].presence || @budget_pins.dig(0, :lat),
      longitude: Setting["map.longitude"].presence || @budget_pins.dig(0, :long),
      zoom: Setting["map.zoom"].presence || 12
    }
  end

  private

    def budget_map_pins(budgets)
      budgets.filter_map do |budget|
        latitude = budget.read_attribute(:map_latitude)
        longitude = budget.read_attribute(:map_longitude)
        next if latitude.blank? || longitude.blank?

        {
          title: budget.name,
          link: budget_path(budget),
          lat: latitude.to_f,
          long: longitude.to_f
        }
      end
    end
end
