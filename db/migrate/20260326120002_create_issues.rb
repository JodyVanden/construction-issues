class CreateIssues < ActiveRecord::Migration[8.1]
  def change
    create_enum :issue_category, %w[structural electrical plumbing finishing waterproofing other]
    create_enum :issue_severity, %w[critical major minor]
    create_enum :issue_status,   %w[open in_progress resolved closed]

    create_table :issues do |t|
      t.references :project,  null: false, foreign_key: { on_delete: :cascade }
      t.references :location, null: false, foreign_key: { on_delete: :restrict }

      t.string :reference,   null: false
      t.string :title,       null: false
      t.text   :description

      t.enum :category, enum_type: :issue_category, null: false
      t.enum :severity, enum_type: :issue_severity, null: false
      t.enum :status,   enum_type: :issue_status,   null: false, default: "open"

      t.references :assigned_to, foreign_key: { to_table: :members }
      t.references :reported_by, null: false, foreign_key: { to_table: :members }

      t.datetime :reported_at, null: false
      t.date     :due_date
      t.datetime :resolved_at

      # Counter caches
      t.integer :photos_count,   null: false, default: 0
      t.integer :comments_count, null: false, default: 0
      t.integer :events_count,   null: false, default: 0

      t.timestamps
    end

    add_index :issues, %i[project_id reference], unique: true
    add_index :issues, :status
    add_index :issues, :severity
  end
end
