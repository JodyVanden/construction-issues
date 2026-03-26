# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

puts "Seeding..."

owner = Member.find_or_create_by!(email_address: "owner@example.com") do |m|
  m.name = "Alice Owner"
  m.role = :owner
  m.password = "password"
end

manager = Member.find_or_create_by!(email_address: "manager@example.com") do |m|
  m.name = "Bob Manager"
  m.role = :manager
  m.password = "password"
end

contractor = Member.find_or_create_by!(email_address: "contractor@example.com") do |m|
  m.name = "Carol Contractor"
  m.role = :contractor
  m.password = "password"
end

project = Project.find_or_create_by!(name: "Harbour View Apartments") do |p|
  p.address = "12 Harbour St, Sydney NSW 2000"
  p.status = :active
  p.created_by = owner
end

levels = [
  { code: "B1", name: "Basement Level 1" },
  { code: "GF", name: "Ground Floor" },
  { code: "L1", name: "Level 1" },
  { code: "L2", name: "Level 2" },
  { code: "RF", name: "Roof" }
]

locations = levels.map do |attrs|
  project.locations.find_or_create_by!(code: attrs[:code]) do |l|
    l.name = attrs[:name]
  end
end

issue_data = [
  { title: "Cracked render on exterior wall", category: :finishing, severity: :major,
    status: :open, location: locations[1], due_date: 5.days.from_now },
  { title: "Missing fire stopping around pipe penetration", category: :plumbing,
    severity: :critical, status: :open, location: locations[0], due_date: 2.days.ago },
  { title: "Incomplete paint to stairwell handrail", category: :finishing,
    severity: :minor, status: :in_progress, location: locations[2], assigned_to: contractor },
  { title: "Waterproofing membrane not turned up to sill", category: :waterproofing,
    severity: :major, status: :open, location: locations[1], due_date: 3.days.from_now },
  { title: "Window sealant missing at junction", category: :waterproofing,
    severity: :minor, status: :resolved, location: locations[2] },
  { title: "Non-compliant balustrade height", category: :structural,
    severity: :critical, status: :open, location: locations[3], due_date: 1.day.ago },
  { title: "Hollow tiles in lobby", category: :finishing,
    severity: :major, status: :in_progress, location: locations[1], assigned_to: contractor },
  { title: "Stormwater grate not installed", category: :plumbing,
    severity: :major, status: :open, location: locations[4], due_date: 7.days.from_now },
  { title: "Electrical conduit exposed in carpark", category: :electrical,
    severity: :major, status: :resolved, location: locations[0] },
  { title: "Door closer adjustment required", category: :other,
    severity: :minor, status: :closed, location: locations[2] }
]

issue_data.each do |attrs|
  next if project.issues.exists?(title: attrs[:title])

  issue = project.issues.create!(
    title: attrs[:title],
    category: attrs[:category],
    severity: attrs[:severity],
    location: attrs[:location],
    reported_by: manager,
    assigned_to: attrs[:assigned_to],
    due_date: attrs[:due_date]
  )

  if attrs[:status] != :open
    Issue::StatusUpdater.new(issue, member: manager).call(attrs[:status].to_s)
  end

  issue.comments.create!(member: owner, body: "Noted on site visit.") if rand > 0.6
end

puts "Done. Members: #{Member.count}, Projects: #{Project.count}, Issues: #{Issue.count}"
