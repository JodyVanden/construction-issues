require "rails_helper"

RSpec.describe "Member::Issues", type: :request do
  let(:owner) { create(:member, :owner) }
  let(:contractor) { create(:member) }
  let(:project) { create(:project, created_by: owner) }
  let(:location) { create(:location, project:) }

  describe "GET /projects/:project_id/issues" do
    before { sign_in_as(owner) }

    it "returns 200" do
      get project_issues_path(project)
      expect(response).to have_http_status(:ok)
    end

    it "lists issues for the project" do
      issue = create(:issue, project:, location:, reported_by: owner)
      get project_issues_path(project)
      expect(response.body).to include(issue.title)
    end

    it "contractors only see their assigned issues" do
      sign_in_as(contractor)
      my_issue    = create(:issue, project:, location:, reported_by: owner, assigned_to: contractor)
      other_issue = create(:issue, project:, location:, reported_by: owner)

      get project_issues_path(project)

      expect(response.body).to include(my_issue.title)
      expect(response.body).not_to include(other_issue.title)
    end
  end

  describe "GET /projects/:project_id/issues/:id" do
    let!(:issue) { create(:issue, project:, location:, reported_by: owner) }

    before { sign_in_as(owner) }

    it "returns 200 and shows the issue" do
      get project_issue_path(project, issue)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(issue.title)
    end
  end

  describe "POST /projects/:project_id/issues" do
    before { sign_in_as(owner) }

    let(:valid_params) do
      {
        issue: {
          title: "Roof leak at grid B4",
          category: "structural",
          severity: "critical",
          location_id: location.id
        }
      }
    end

    it "creates an issue and redirects to it" do
      expect {
        post project_issues_path(project), params: valid_params
      }.to change(Issue, :count).by(1)

      expect(response).to redirect_to(project_issue_path(project, Issue.last))
    end

    it "sets the current member as reported_by" do
      post project_issues_path(project), params: valid_params
      expect(Issue.last.reported_by).to eq(owner)
    end

    it "records a created event" do
      expect {
        post project_issues_path(project), params: valid_params
      }.to change(Event, :count).by(1)

      expect(Event.last.action).to eq("created")
    end

    it "renders new with 422 when invalid" do
      post project_issues_path(project), params: { issue: { title: "" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end

    context "when authenticated as contractor" do
      before { sign_in_as(contractor) }

      it "is unauthorized" do
        post project_issues_path(project), params: valid_params
        expect(response).to redirect_to(root_path)
      end
    end
  end

  describe "PATCH /projects/:project_id/issues/:id/status" do
    let!(:issue) { create(:issue, project:, location:, reported_by: owner) }

    context "when authenticated as owner" do
      before { sign_in_as(owner) }

      it "updates the status and redirects" do
        patch status_project_issue_path(project, issue), params: { status: "in_progress" }

        expect(issue.reload.status).to eq("in_progress")
        expect(response).to redirect_to(project_issue_path(project, issue))
      end

      it "records a status change event" do
        expect {
          patch status_project_issue_path(project, issue), params: { status: "resolved" }
        }.to change(Event, :count).by(1)
      end
    end

    context "when authenticated as contractor" do
      before { sign_in_as(contractor) }

      it "is unauthorized (contractor cannot update status)" do
        patch status_project_issue_path(project, issue), params: { status: "resolved" }
        expect(response).to redirect_to(root_path)
      end
    end
  end

  describe "DELETE /projects/:project_id/issues/:id" do
    let!(:issue) { create(:issue, project:, location:, reported_by: owner) }

    context "when authenticated as owner" do
      before { sign_in_as(owner) }

      it "destroys the issue and redirects to index" do
        expect {
          delete project_issue_path(project, issue)
        }.to change(Issue, :count).by(-1)

        expect(response).to redirect_to(project_issues_path(project))
      end
    end

    context "when authenticated as contractor" do
      before { sign_in_as(contractor) }

      it "is unauthorized" do
        delete project_issue_path(project, issue)
        expect(response).to redirect_to(root_path)
      end
    end
  end
end
