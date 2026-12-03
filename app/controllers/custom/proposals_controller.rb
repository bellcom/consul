require_dependency Rails.root.join("app", "controllers", "proposals_controller").to_s

class ProposalsController < ApplicationController
  prepend_before_action :load_hidden_proposal_for_author_or_staff,
                        only: [:show, :edit, :update]

  def publish
    @proposal.publish
    @proposal.hide

    redirect_to proposals_path,
                notice: t("proposals.notice.published_and_hidden_for_review")
  end

  private

    def load_hidden_proposal_for_author_or_staff
      proposal = Proposal.with_hidden.find_by(id: params[:id])

      return unless proposal&.hidden?
      return unless current_user
      return unless proposal.author_id == current_user.id ||
                    current_user.administrator? ||
                    current_user.moderator?

      @proposal = proposal
    end

    def discard_archived
      unless @current_order == "archival_date" || params[:selected].present?
        @resources = @resources.not_archived
      end

      @resources = @resources.where(
        "proposals.ignored_flag_at IS NULL OR proposals.ignored_flag_at > ?",
        Setting.archived_proposals_date_limit
      )
    end
end
