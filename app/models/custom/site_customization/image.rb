load Rails.root.join("app", "models", "site_customization", "image.rb")

class SiteCustomization::Image
  updated_images = VALID_IMAGES.merge("footer_panorama" => [1600, 400])
  remove_const(:VALID_IMAGES)
  const_set(:VALID_IMAGES, updated_images.freeze)

  alias_method :consul_check_image, :check_image

  private

    def check_image
      return if name == "footer_panorama"

      consul_check_image
    end
end
