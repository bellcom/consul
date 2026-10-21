load Rails.root.join("app", "components", "shared", "avatar_component.rb")

class Shared::AvatarComponent
  private

    def initial
      record.name.to_s.first&.upcase || "?"
    end
end
