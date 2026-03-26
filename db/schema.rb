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

ActiveRecord::Schema[8.1].define(version: 2026_03_26_120001) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  # Custom types defined in this database.
  # Note that some types may not work with other database engines. Be careful if changing database.
  create_enum "member_role", ["owner", "manager", "contractor"]
  create_enum "project_status", ["active", "completed", "archived"]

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

  add_foreign_key "locations", "projects", on_delete: :cascade
  add_foreign_key "projects", "members", column: "created_by_id"
  add_foreign_key "sessions", "members"
end
