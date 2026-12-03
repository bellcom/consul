require_dependency Rails.root.join(
  "app",
  "controllers",
  "admin",
  "hidden_proposals_controller"
).to_s

class Admin::HiddenProposalsController < Admin::BaseController
  def index
    @proposals = hidden_content(Proposal.all)
    @draft_proposals = Proposal.draft.sort_by_created_at
  end

  def restore
    @proposal.publish if @proposal.draft?

    @proposal.restore(recursive: true)
    @proposal.ignore_flag

    Activity.log(current_user, :restore, @proposal)
    redirect_with_query_params_to(action: :index)
  end
end
