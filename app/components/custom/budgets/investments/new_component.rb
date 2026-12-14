class Budgets::Investments::NewComponent < ApplicationComponent; end

load Rails.root.join("app", "components", "budgets", "investments", "new_component.rb")

class Budgets::Investments::NewComponent
  def investment
    helpers.controller.instance_variable_get(:@investment)
  end

  def fact_items
    items = [[t("budgets.investments.form.area"), budget.name]]

    if budget.single_heading?
      heading = budget.headings.first
      items << [t("budgets.investments.form.theme"), heading.name]
      if budget.show_money?
        items << [t("budgets.investments.form.budget"), budget.formatted_heading_price(heading)]
      end
    elsif budget.show_money?
      total = budget.headings.sum(:price).to_i
      items << [t("budgets.investments.form.budget"), budget.formatted_amount(total)] if total.positive?
    end

    if (deadline = proposal_deadline)
      items << [t("budgets.investments.form.deadline"), deadline]
    end

    items
  end

  def proposal_deadline
    phase = budget.phases.find { |item| item.kind == "accepting" }
    finish_on = phase&.ends_at&.to_date&.-(1.day)
    return if finish_on.blank?

    "#{finish_on.day}. #{t("budgets.show.phase_months")[finish_on.month - 1]} #{finish_on.year}"
  end

  def drawing?
    SiteCustomization::Image.image_for("budget_investment_new.png").present?
  end
end
