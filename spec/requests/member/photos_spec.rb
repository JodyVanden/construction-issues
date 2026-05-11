require "rails_helper"

RSpec.describe "Member::Photos", type: :request do
  let(:owner) { create(:member, :owner) }
  let(:project) { create(:project, created_by: owner) }
  let(:location) { create(:location, project:) }
  let(:issue) { create(:issue, project:, location:, reported_by: owner) }

  let(:test_image) do
    Tempfile.new(["photo", ".jpg"]).tap do |f|
      # Minimal valid JPEG header bytes
      f.binmode
      f.write("\xFF\xD8\xFF\xE0\x00\x10JFIF\x00\x01\x01\x00\x00\x01\x00\x01\x00\x00")
      f.rewind
    end
  end

  let(:uploaded_file) { Rack::Test::UploadedFile.new(test_image.path, "image/jpeg") }

  after { test_image.close! }

  describe "POST /projects/:project_id/issues/:issue_id/photos" do
    context "when authenticated as owner" do
      before { sign_in_as(owner) }

      it "uploads a photo and redirects to the issue" do
        expect {
          post project_issue_photos_path(project, issue),
            params: { photo: { file: uploaded_file, caption: "Front wall crack" } }
        }.to change(Photo, :count).by(1)

        expect(response).to redirect_to(project_issue_path(project, issue))
        follow_redirect!
        expect(response.body).to include("Photo uploaded")
      end

      it "attaches the file to the photo" do
        post project_issue_photos_path(project, issue),
          params: { photo: { file: uploaded_file } }

        expect(Photo.last.file).to be_attached
      end

      it "saves an optional caption" do
        post project_issue_photos_path(project, issue),
          params: { photo: { file: uploaded_file, caption: "Crack detail" } }

        expect(Photo.last.caption).to eq("Crack detail")
      end

      it "rejects upload with no file" do
        expect {
          post project_issue_photos_path(project, issue),
            params: { photo: { caption: "No file" } }
        }.not_to change(Photo, :count)

        expect(response).to redirect_to(project_issue_path(project, issue))
        follow_redirect!
        expect(response.body).to include("Please select a file")
      end

      it "records a photo_added event" do
        expect {
          post project_issue_photos_path(project, issue),
            params: { photo: { file: uploaded_file } }
        }.to change { issue.events.where(action: :photo_added).count }.by(1)
      end
    end

    context "when unauthenticated" do
      it "redirects to sign in" do
        post project_issue_photos_path(project, issue),
          params: { photo: { file: uploaded_file } }

        expect(response).to redirect_to(new_session_path)
      end
    end
  end

  describe "DELETE /projects/:project_id/issues/:issue_id/photos/:id" do
    let!(:photo) { create(:photo, issue:) }

    before do
      photo.file.attach(
        io: StringIO.new("fake"),
        filename: "test.jpg",
        content_type: "image/jpeg"
      )
    end

    context "when authenticated as owner" do
      before { sign_in_as(owner) }

      it "destroys the photo and redirects" do
        expect {
          delete project_issue_photo_path(project, issue, photo)
        }.to change(Photo, :count).by(-1)

        expect(response).to redirect_to(project_issue_path(project, issue))
      end
    end

    context "when authenticated as contractor" do
      let(:contractor) { create(:member) }

      before { sign_in_as(contractor) }

      it "is unauthorized" do
        delete project_issue_photo_path(project, issue, photo)
        expect(response).to redirect_to(root_path)
      end
    end
  end
end
