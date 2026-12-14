load Rails.root.join("app", "components", "admin", "site_customization", "images", "index_component.rb")

class Admin::SiteCustomization::Images::IndexComponent
  alias_method :consul_image_hint, :image_hint

  private

    def image_hint(image)
      case image.name
      when "footer_panorama"
        t("custom.homepage.footer_panorama_hint")
      when "budgets_overview"
        t("custom.homepage.budgets_overview_hint")
      when "budget_involvement"
        t("custom.homepage.budget_involvement_hint")
      when "budget_investments"
        t("custom.homepage.budget_investments_hint")
      when "budget_investment_new"
        t("custom.homepage.budget_investment_new_hint")
      when "budget_ballot"
        t("custom.homepage.budget_ballot_hint")
      when "budget_results"
        t("custom.homepage.budget_results_hint")
      when "budget_executions"
        t("custom.homepage.budget_executions_hint")
      when "budget_faq"
        t("custom.homepage.budget_faq_hint")
      when "budget_vote_guide"
        t("custom.homepage.budget_vote_guide_hint")
      else
        consul_image_hint(image)
      end
    end
end
