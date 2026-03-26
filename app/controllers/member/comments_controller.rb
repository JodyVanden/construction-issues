class Member::CommentsController < Member::ApplicationController
  before_action :set_project_and_issue

  def create
    @comment = @issue.comments.new(comment_params)
    @comment.member = @member
    authorize! @comment, to: :create?

    if @comment.save
      @issue.events.create!(member: @member, action: :comment_added)
      redirect_to project_issue_path(@project, @issue), notice: "Comment added."
    else
      redirect_to project_issue_path(@project, @issue), alert: "Comment could not be saved."
    end
  end

  def destroy
    @comment = @issue.comments.find(params[:id])
    authorize! @comment, to: :destroy?
    @comment.destroy
    redirect_to project_issue_path(@project, @issue), status: :see_other
  end

  private

  def set_project_and_issue
    @project = Project.find(params[:project_id])
    @issue   = @project.issues.find(params[:issue_id])
  end

  def comment_params
    params.require(:comment).permit(:body)
  end
end
