# Aarhus customization:
# Keep custom images and content blocks under Settings as in the legacy installation.
#
# The upstream Admin::MenuComponent is loaded first and only the methods below
# are overridden. This keeps the customization separate from upstream code.

load Rails.root.join("app", "components", "admin", "menu_component.rb")

class Admin::MenuComponent
  private

    def settings?
      controllers_names = %w[
        settings
        tenants
        tags
        locales
        geozones
        local_census_records
        imports
        images
        content_blocks
      ]

      controllers_names.include?(controller_name)
    end

    def customization?
      controllers_names = %w[
        pages
        banners
        information_texts
        documents
      ]

      (controllers_names.include?(controller_name) || homepage? || pages?) &&
        controller.class.module_parent != Admin::Poll::Questions::Options
    end

    def site_customization_links
      section(
        t("admin.menu.title_site_customization"),
        active: customization?,
        class: "site-customization-link"
      ) do
        link_list(
          homepage_link,
          pages_link,
          banners_link,
          information_texts_link,
          documents_link
        )
      end
    end

    def settings_links
      section(t("admin.menu.title_settings"), active: settings?, class: "settings-link") do
        link_list(
          settings_link,
          tenants_link,
          tags_link,
          (locales_link if I18n.available_locales.many?),
          geozones_link,
          images_link,
          content_blocks_link,
          local_census_records_link
        )
      end
    end
end
