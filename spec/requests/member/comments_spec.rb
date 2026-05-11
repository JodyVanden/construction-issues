require "rails_helper"

RSpec.describe "Member::Comments", type: :request do
  let(:owner) { create(:member, :owner) }
  let(:contractor) { create(:member) }
  let(:project) { create(:project, created_by: owner) }
  let(:location) { create(:location, project:) }
  let(:issue) { create(:issue, project:, location:, reported_by: owner) }

  describe "POST /projects/:project_id/issues/:issue_id/comments" do
    context "when authenticated" do
      before { sign_in_as(contractor) }

      it "creates a comment and redirects to the issue" do
        expect {
          post project_issue_comments_path(project, issue),
            params: { comment: { body: "This needs urgent attention." } }
        }.to change(Comment, :count).by(1)

        expect(response).to redirect_to(project_issue_path(project, issue))
      end

      it "saves the comment body" do
        post project_issue_comments_path(project, issue),
          params: { comment: { body: "Checked on site today." } }

        expect(Comment.last.body).to eq("Checked on site today.")
      end

      it "associates the comment with the current member" do
        post project_issue_comments_path(project, issue),
          params: { comment: { body: "My comment" } }

        expect(Comment.last.member).to eq(contractor)
      end

      it "associates the comment with the issue" do
        post project_issue_comments_path(project, issue),
          params: { comment: { body: "My comment" } }

        expect(Comment.last.issue).to eq(issue)
      end
    end

    context "when unauthenticated" do
      it "redirects to sign in" do
        post project_issue_comments_path(project, issue),
          params: { comment: { body: "Sneaky comment" } }

        expect(response).to redirect_to(new_session_path)
      end
    end
  end

  describe "DELETE /projects/:project_id/issues/:issue_id/comments/:id" do
    let!(:comment) { create(:comment, issue:, member: contractor) }

    context "when authenticated as the comment author (contractor)" do
      before { sign_in_as(contractor) }

      it "destroys the comment and redirects" do
        expect {
          delete project_issue_comment_path(project, issue, comment)
        }.to change(Comment, :count).by(-1)

        expect(response).to redirect_to(project_issue_path(project, issue))
      end
    end

    context "when authenticated as owner" do
      before { sign_in_as(owner) }

      it "can delete any comment" do
        expect {
          delete project_issue_comment_path(project, issue, comment)
        }.to change(Comment, :count).by(-1)
      end
    end

    context "when authenticated as a different contractor" do
      let(:other_contractor) { create(:member) }

      before { sign_in_as(other_contractor) }

      it "is unauthorized" do
        delete project_issue_comment_path(project, issue, comment)
        expect(response).to redirect_to(root_path)
      end
    end
  end
end
