class Member::ProjectsController < Member::ApplicationController
  def index
    authorize! Project, to: :index?
    pagy_request = Pagy::Request.new(request: request, limit: 20)
    @pagy, @projects = Pagy::OffsetPaginator.paginate(Project.recent.includes(:created_by), request: pagy_request, limit: 20)
  end

  def show
    @project = find_project
    @open_count        = @project.issues.where(status: "open").count
    @in_progress_count = @project.issues.where(status: "in_progress").count
    @resolved_count    = @project.issues.where(status: "resolved").count
    @overdue_issues    = Issue::OverdueQuery.new(@project.issues).call
    scope = @project.issues.recent.includes(:location, :reported_by)
    scope = scope.where(status: params[:status]) if params[:status].present?
    @status_filter     = params[:status].presence
    @recent_issues     = scope.limit(10)
  end

  def new
    authorize! Project, to: :create?
    @project = Project.new
  end

  def create
    @project = Project.new(project_params.merge(created_by: @member))
    authorize! @project, to: :create?

    if @project.save
      redirect_to project_path(@project), notice: "Project created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @project = find_project
  end

  def update
    @project = find_project

    if @project.update(project_params)
      redirect_to project_path(@project), notice: "Project updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @project = find_project
    @project.destroy
    redirect_to projects_path, status: :see_other
  end

  private

  def find_project
    project = Project.find(params[:id])
    authorize! project
    project
  end

  def project_params
    params.require(:project).permit(:name, :address, :status)
  end
end
