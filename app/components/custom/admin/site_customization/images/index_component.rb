load Rails.root.join("app", "components", "admin", "site_customization", "images", "index_component.rb")

class Admin::SiteCustomization::Images::IndexComponent
  alias_method :consul_image_hint, :image_hint

  private

    def image_hint(image)
      if image.name == "footer_panorama"
        t("custom.homepage.footer_panorama_hint")
      else
        consul_image_hint(image)
      end
    end
end
