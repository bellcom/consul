class Budgets::Investments::FormComponent < ApplicationComponent; end

load Rails.root.join("app", "components", "budgets", "investments", "form_component.rb")

class Budgets::Investments::FormComponent
  def initialize(investment, url:, grouped: false)
    @investment = investment
    @url = url
    @grouped = grouped
  end

  def grouped?
    @grouped
  end
end
