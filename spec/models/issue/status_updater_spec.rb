require "rails_helper"

RSpec.describe Issue::StatusUpdater do
  let(:manager) { create(:member, :manager) }
  let(:issue)   { create(:issue) }

  describe "#call" do
    it "changes the issue status" do
      described_class.new(issue, member: manager).call("in_progress")
      expect(issue.reload.status).to eq("in_progress")
    end

    it "creates a status_changed event" do
      expect {
        described_class.new(issue, member: manager).call("in_progress")
      }.to change { issue.events.count }.by(1)

      event = issue.events.last
      expect(event.action).to eq("status_changed")
      expect(event.from_value).to eq("open")
      expect(event.to_value).to eq("in_progress")
      expect(event.member).to eq(manager)
    end

    it "sets resolved_at when status becomes resolved" do
      described_class.new(issue, member: manager).call("resolved")
      expect(issue.reload.resolved_at).to be_present
    end

    it "sets resolved_at when status becomes closed" do
      described_class.new(issue, member: manager).call("closed")
      expect(issue.reload.resolved_at).to be_present
    end

    it "does not overwrite an existing resolved_at" do
      original_time = 2.days.ago
      issue.update_columns(resolved_at: original_time, status: "resolved")

      described_class.new(issue, member: manager).call("closed")
      expect(issue.reload.resolved_at.to_i).to eq(original_time.to_i)
    end

    it "does not set resolved_at for non-terminal statuses" do
      described_class.new(issue, member: manager).call("in_progress")
      expect(issue.reload.resolved_at).to be_nil
    end
  end
end
