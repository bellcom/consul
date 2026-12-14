load Rails.root.join("app", "models", "site_customization", "image.rb")

class SiteCustomization::Image
  updated_images = VALID_IMAGES.merge(
    "footer_panorama" => [1600, 400],
    "budgets_overview" => [460, 280],
    "budget_involvement" => [460, 280],
    "budget_investments" => [460, 280],
    "budget_investment_new" => [460, 280],
    "budget_ballot" => [460, 280],
    "budget_results" => [460, 280],
    "budget_executions" => [460, 280],
    "budget_faq" => [460, 280],
    "budget_vote_guide" => [460, 280]
  )
  remove_const(:VALID_IMAGES)
  const_set(:VALID_IMAGES, updated_images.freeze)

  FLEXIBLE_IMAGES = %w[footer_panorama budgets_overview budget_involvement budget_investments budget_investment_new budget_ballot budget_results budget_executions budget_faq budget_vote_guide].freeze

  alias_method :consul_check_image, :check_image

  private

    def check_image
      return if FLEXIBLE_IMAGES.include?(name)

      consul_check_image
    end
end
