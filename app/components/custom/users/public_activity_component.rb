require_dependency Rails.root.join(
  "app",
  "components",
  "users",
  "public_activity_component"
).to_s

class Users::PublicActivityComponent < ApplicationComponent
  private

    def proposals
      scope =
        if current_user == user ||
           current_user&.administrator? ||
           current_user&.moderator?
          Proposal.with_hidden
        else
          Proposal.all
        end

      scope.where(author_id: user.id)
    end
end
