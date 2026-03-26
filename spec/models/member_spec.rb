require "rails_helper"

RSpec.describe Member, type: :model do
  describe "validations" do
    it "is valid with required attributes" do
      expect(build(:member)).to be_valid
    end

    it "requires name" do
      expect(build(:member, name: nil)).not_to be_valid
    end

    it "requires email_address" do
      expect(build(:member, email_address: nil)).not_to be_valid
    end

    it "requires unique email_address" do
      create(:member, email_address: "test@example.com")
      expect(build(:member, email_address: "test@example.com")).not_to be_valid
    end

    it "normalizes email_address to lowercase" do
      member = create(:member, email_address: "Test@EXAMPLE.COM")
      expect(member.email_address).to eq("test@example.com")
    end
  end

  describe "roles" do
    it "defaults to contractor" do
      expect(build(:member)).to be_contractor
    end

    it "supports owner role" do
      expect(build(:member, :owner)).to be_owner
    end

    it "supports manager role" do
      expect(build(:member, :manager)).to be_manager
    end
  end
end
