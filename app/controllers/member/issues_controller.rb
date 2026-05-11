class Member::IssuesController < Member::ApplicationController
  before_action :set_project

  def index
    authorize! Issue, to: :index?
    base = @project.issues.includes(:location, :assigned_to, :reported_by)
    base = base.where(assigned_to: @member) if @member.contractor?
    filtered = Issue::FilterQuery.new(base.recent).call(filter_params)
    pagy_request = Pagy::Request.new(request: request, limit: 25)
    @pagy, @issues = Pagy::OffsetPaginator.paginate(filtered, request: pagy_request, limit: 25)
  end

  def show
    @issue = find_issue
    @events = @issue.events.includes(:member).order(:created_at)
  end

  def new
    authorize! Issue, to: :create?
    @issue = @project.issues.new
  end

  def create
    @issue = @project.issues.new(issue_params)
    @issue.reported_by = @member
    authorize! @issue, to: :create?

    if @issue.save
      @issue.events.create!(member: @member, action: :created, to_value: @issue.status)
      redirect_to project_issue_path(@project, @issue)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @issue = find_issue
  end

  def update
    @issue = find_issue

    if @issue.update(issue_params)
      redirect_to project_issue_path(@project, @issue), notice: "Issue updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def status
    @issue = @project.issues.find(params[:id])
    authorize! @issue, to: :update_status?
    Issue::StatusUpdater.new(@issue, member: @member).call(params[:status])
    redirect_to project_issue_path(@project, @issue)
  rescue ActionPolicy::Unauthorized
    raise
  rescue => err
    Rails.error.report(err, handled: true)
    redirect_to project_issue_path(@project, @issue), alert: "Status could not be updated."
  end

  def destroy
    @issue = find_issue
    @issue.destroy
    redirect_to project_issues_path(@project), status: :see_other
  end

  private

  def set_project
    @project = Project.find(params[:project_id])
  end

  def find_issue
    issue = @project.issues.find(params[:id])
    authorize! issue
    issue
  end

  def issue_params
    params.require(:issue).permit(
      :title, :description, :category, :severity,
      :location_id, :assigned_to_id, :due_date
    )
  end

  def filter_params
    params.permit(:status, :severity, :category, :location_id, :assigned_to_id)
  end
end
