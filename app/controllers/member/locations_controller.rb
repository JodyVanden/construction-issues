class Member::LocationsController < Member::ApplicationController
  before_action :set_project

  def index
    authorize! Location, to: :index?
    @locations = @project.locations.ordered
  end

  def show
    @location = find_location
  end

  def new
    authorize! Location, to: :create?
    @location = @project.locations.new
  end

  def create
    @location = @project.locations.new(location_params)
    authorize! @location, to: :create?

    if @location.save
      redirect_to project_location_path(@project, @location), notice: "Location created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @location = find_location
  end

  def update
    @location = find_location

    if @location.update(location_params)
      redirect_to project_location_path(@project, @location), notice: "Location updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @location = find_location
    @location.destroy
    redirect_to project_locations_path(@project), status: :see_other
  end

  private

  def set_project
    @project = Project.find(params[:project_id])
  end

  def find_location
    location = @project.locations.find(params[:id])
    authorize! location
    location
  end

  def location_params
    params.require(:location).permit(:name, :code)
  end
end
