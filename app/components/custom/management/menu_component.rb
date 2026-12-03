load Rails.root.join("app", "components", "management", "menu_component.rb")

class Management::MenuComponent
  private

    def user_links
      section(t("management.menu.users"), active: true, class: "users-link") do
        link_list(
          create_user_link,
          select_user_link,
          (reset_password_email_link if managed_user.email),
          reset_password_manually_link,
          create_proposal_link,
          support_proposals_link,
          (create_budget_investment_link if Setting["process.budgets"]),
          (support_budget_investments_link if Setting["process.budgets"])
        )
      end
    end

    def create_user_link
      [
        t("management.users.create_user"),
        new_management_user_path,
        create_user?
      ]
    end

    def create_user?
      controller_name == "users" && action_name == "new"
    end
end
