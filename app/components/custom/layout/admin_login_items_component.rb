# The public header does not offer Moderation. Administrators still reach it from the admin area.

load Rails.root.join("app", "components", "layout", "admin_login_items_component.rb")

class Layout::AdminLoginItemsComponent
  alias_method :consul_admin_links, :admin_links

  private

    def admin_links
      consul_admin_links.reject { |link| link&.last == moderation_root_path }
    end
end
