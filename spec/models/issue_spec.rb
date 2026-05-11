require "rails_helper"

RSpec.describe Issue, type: :model do
  describe "validations" do
    it "is valid with required attributes" do
      expect(build(:issue)).to be_valid
    end

    it "requires title" do
      expect(build(:issue, title: nil)).not_to be_valid
    end

    it "requires category" do
      expect(build(:issue, category: nil)).not_to be_valid
    end

    it "requires severity" do
      expect(build(:issue, severity: nil)).not_to be_valid
    end

    it "normalizes title by stripping whitespace" do
      issue = create(:issue, title: "  Cracked wall  ")
      expect(issue.title).to eq("Cracked wall")
    end
  end

  describe "#days_open" do
    it "counts days from reported_at to today for open issues" do
      issue = create(:issue)
      issue.update_columns(reported_at: (Date.today - 5).beginning_of_day)
      expect(issue.days_open).to eq(5)
    end

    it "counts days from reported_at to resolved_at for resolved issues" do
      issue = create(:issue)
      issue.update_columns(
        reported_at: 10.days.ago,
        resolved_at: 3.days.ago,
        status: "resolved"
      )
      expect(issue.days_open).to eq(7)
    end
  end

  describe "reference auto-generation" do
    it "assigns ISS-001 for the first issue in a project" do
      issue = create(:issue)
      expect(issue.reference).to eq("ISS-001")
    end

    it "assigns sequential references within the same project" do
      project = create(:project)
      location = create(:location, project:)
      member = create(:member)

      first  = create(:issue, project:, location:, reported_by: member)
      second = create(:issue, project:, location:, reported_by: member)

      expect(first.reference).to eq("ISS-001")
      expect(second.reference).to eq("ISS-002")
    end

    it "restarts the sequence per project" do
      issue_a = create(:issue)
      issue_b = create(:issue) # different project

      expect(issue_a.reference).to eq("ISS-001")
      expect(issue_b.reference).to eq("ISS-001")
    end
  end

  describe "status scopes" do
    it "open_or_in_progress excludes resolved and closed" do
      open_issue     = create(:issue)
      resolved_issue = create(:issue)
      resolved_issue.update_columns(status: "resolved")

      expect(Issue.open_or_in_progress).to include(open_issue)
      expect(Issue.open_or_in_progress).not_to include(resolved_issue)
    end
  end
end
