class Member::PhotosController < Member::ApplicationController
  before_action :set_project_and_issue

  def create
    file = params.dig(:photo, :file)
    return redirect_to(project_issue_path(@project, @issue), alert: "Please select a file.") unless file

    @photo = @issue.photos.new(caption: params.dig(:photo, :caption))
    @photo.file.attach(file)
    authorize! @photo, to: :create?

    if @photo.save
      @issue.events.create!(member: @member, action: :photo_added, to_value: @photo.file.filename.to_s)
      redirect_to project_issue_path(@project, @issue), notice: "Photo uploaded."
    else
      redirect_to project_issue_path(@project, @issue), alert: "Photo could not be uploaded."
    end
  end

  def destroy
    @photo = @issue.photos.find(params[:id])
    authorize! @photo, to: :destroy?
    @photo.destroy
    redirect_to project_issue_path(@project, @issue), status: :see_other
  end

  private

  def set_project_and_issue
    @project = Project.find(params[:project_id])
    @issue   = @project.issues.find(params[:issue_id])
  end

  def photo_params
    params.require(:photo).permit(:caption)
  end
end
