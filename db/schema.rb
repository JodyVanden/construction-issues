# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_03_26_120006) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  # Custom types defined in this database.
  # Note that some types may not work with other database engines. Be careful if changing database.
  create_enum "event_action", ["created", "status_changed", "severity_changed", "assigned", "photo_added", "comment_added"]
  create_enum "issue_category", ["structural", "electrical", "plumbing", "finishing", "waterproofing", "other"]
  create_enum "issue_severity", ["critical", "major", "minor"]
  create_enum "issue_status", ["open", "in_progress", "resolved", "closed"]
  create_enum "member_role", ["owner", "manager", "contractor"]
  create_enum "project_status", ["active", "completed", "archived"]

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "comments", force: :cascade do |t|
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.bigint "issue_id", null: false
    t.bigint "member_id", null: false
    t.datetime "updated_at", null: false
    t.index ["issue_id"], name: "index_comments_on_issue_id"
    t.index ["member_id"], name: "index_comments_on_member_id"
  end

  create_table "events", force: :cascade do |t|
    t.enum "action", null: false, enum_type: "event_action"
    t.datetime "created_at", null: false
    t.string "from_value"
    t.bigint "issue_id", null: false
    t.bigint "member_id", null: false
    t.string "to_value"
    t.datetime "updated_at", null: false
    t.index ["issue_id"], name: "index_events_on_issue_id"
    t.index ["member_id"], name: "index_events_on_member_id"
  end

  create_table "issues", force: :cascade do |t|
    t.bigint "assigned_to_id"
    t.enum "category", null: false, enum_type: "issue_category"
    t.integer "comments_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.date "due_date"
    t.integer "events_count", default: 0, null: false
    t.bigint "location_id", null: false
    t.integer "photos_count", default: 0, null: false
    t.bigint "project_id", null: false
    t.string "reference", null: false
    t.datetime "reported_at", null: false
    t.bigint "reported_by_id", null: false
    t.datetime "resolved_at"
    t.enum "severity", null: false, enum_type: "issue_severity"
    t.enum "status", default: "open", null: false, enum_type: "issue_status"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["assigned_to_id"], name: "index_issues_on_assigned_to_id"
    t.index ["location_id"], name: "index_issues_on_location_id"
    t.index ["project_id", "reference"], name: "index_issues_on_project_id_and_reference", unique: true
    t.index ["project_id"], name: "index_issues_on_project_id"
    t.index ["reported_by_id"], name: "index_issues_on_reported_by_id"
    t.index ["severity"], name: "index_issues_on_severity"
    t.index ["status"], name: "index_issues_on_status"
  end

  create_table "locations", force: :cascade do |t|
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.integer "issues_count", default: 0, null: false
    t.string "name", null: false
    t.bigint "project_id", null: false
    t.datetime "updated_at", null: false
    t.index ["project_id", "code"], name: "index_locations_on_project_id_and_code", unique: true
    t.index ["project_id"], name: "index_locations_on_project_id"
  end

  create_table "members", force: :cascade do |t|
    t.string "company"
    t.datetime "created_at", null: false
    t.string "email_address", null: false
    t.string "name", null: false
    t.string "password_digest"
    t.integer "projects_count", default: 0, null: false
    t.string "provider"
    t.enum "role", default: "contractor", null: false, enum_type: "member_role"
    t.integer "sessions_count", default: 0, null: false
    t.string "uid"
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_members_on_email_address", unique: true
    t.index ["provider", "uid"], name: "index_members_on_provider_and_uid", unique: true
  end

  create_table "photos", force: :cascade do |t|
    t.string "caption"
    t.datetime "created_at", null: false
    t.bigint "issue_id", null: false
    t.datetime "taken_at"
    t.datetime "updated_at", null: false
    t.index ["issue_id"], name: "index_photos_on_issue_id"
  end

  create_table "projects", force: :cascade do |t|
    t.string "address"
    t.datetime "created_at", null: false
    t.bigint "created_by_id", null: false
    t.integer "issues_count", default: 0, null: false
    t.integer "locations_count", default: 0, null: false
    t.string "name", null: false
    t.enum "status", default: "active", null: false, enum_type: "project_status"
    t.datetime "updated_at", null: false
    t.index ["created_by_id"], name: "index_projects_on_created_by_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.bigint "member_id", null: false
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.index ["member_id"], name: "index_sessions_on_member_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "comments", "issues", on_delete: :cascade
  add_foreign_key "comments", "members", on_delete: :restrict
  add_foreign_key "events", "issues", on_delete: :cascade
  add_foreign_key "events", "members", on_delete: :restrict
  add_foreign_key "issues", "locations", on_delete: :restrict
  add_foreign_key "issues", "members", column: "assigned_to_id"
  add_foreign_key "issues", "members", column: "reported_by_id"
  add_foreign_key "issues", "projects", on_delete: :cascade
  add_foreign_key "locations", "projects", on_delete: :cascade
  add_foreign_key "photos", "issues", on_delete: :cascade
  add_foreign_key "projects", "members", column: "created_by_id"
  add_foreign_key "sessions", "members"
end
