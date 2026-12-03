load Rails.root.join("app", "models", "user.rb")

class User
  attr_accessor :create_as_administrator
  def name
    organization? ? organization.name : (fullname.present? ? fullname : username)
  end
end
