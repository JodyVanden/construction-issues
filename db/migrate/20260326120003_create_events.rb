class CreateEvents < ActiveRecord::Migration[8.1]
  def change
    create_enum :event_action, %w[created status_changed severity_changed assigned photo_added comment_added]

    create_table :events do |t|
      t.references :issue,  null: false, foreign_key: { on_delete: :cascade }
      t.references :member, null: false, foreign_key: { on_delete: :restrict }

      t.enum   :action,     enum_type: :event_action, null: false
      t.string :from_value
      t.string :to_value

      t.timestamps
    end
  end
end
