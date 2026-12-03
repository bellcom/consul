require_dependency Rails.root.join("app", "models", "proposal").to_s

class Proposal < ApplicationRecord
  scope :published, -> {
    where(
      "proposals.ignored_flag_at IS NULL OR proposals.ignored_flag_at > ?",
      Setting.archived_proposals_date_limit
    ).where.not(published_at: nil)
  }

  def editable_by?(user)
    (author_id == user&.id || user&.administrator?) && editable?
  end

  def archived?
    archival_reference_date <= Setting.archived_proposals_date_limit
  end

  private

    def archival_reference_date
      ignored_flag_at || published_at || created_at
    end
end
