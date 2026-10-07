load Rails.root.join("app", "models", "user.rb")

class User
  def name
    organization? ? organization.name : (fullname.present? ? fullname : username)
  end
end
