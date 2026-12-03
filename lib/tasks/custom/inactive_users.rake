namespace :inactive_users do
  desc "Report or erase users inactive for the configured number of years"
  task remove: :environment do
    years = ENV.fetch("INACTIVE_USERS_REMOVAL_YEARS", "0").to_i
    dry_run = ENV.fetch("DRY_RUN", "1") != "0"

    if years <= 0
      puts "Inactive user removal disabled: INACTIVE_USERS_REMOVAL_YEARS=#{years}"
      next
    end

    threshold = Time.current - years.years

    puts "Inactive threshold: #{threshold}"
    puts "Mode: #{dry_run ? 'DRY RUN' : 'ERASE'}"

    users = User.active.where("last_sign_in_at < ?", threshold)

    candidates = users.reject do |user|
      user.administrator? ||
        user.moderator? ||
        user.manager? ||
        user.valuator? ||
        user.organization? ||
        user.official? ||
        user.poll_officer? ||
        user.sdg_manager?
    end

    puts "Candidates: #{candidates.count}"

    candidates.each do |user|
      puts [
        "id=#{user.id}",
        "email=#{user.email.inspect}",
        "username=#{user.username.inspect}",
        "last_sign_in_at=#{user.last_sign_in_at}"
      ].join(" | ")

      unless dry_run
        user.erase("Removed due to inactivity for #{years} years")
      end
    end
  end
end
