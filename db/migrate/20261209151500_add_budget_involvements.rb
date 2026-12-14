class AddBudgetInvolvements < ActiveRecord::Migration[7.2]
  def change
    create_table :budget_involvements do |t|
      t.integer :budget_id, null: false
      t.string :icon
      t.integer :position, null: false, default: 0
      t.timestamps
    end

    add_index :budget_involvements, :budget_id
    add_foreign_key :budget_involvements, :budgets

    create_table :budget_involvement_translations do |t|
      t.references :budget_involvement, null: false, foreign_key: true, index: false
      t.string :locale, null: false
      t.string :date_label
      t.string :title
      t.text :description
      t.timestamps
    end

    add_index :budget_involvement_translations,
              [:budget_involvement_id, :locale],
              unique: true,
              name: "index_budget_involvement_translations_on_involvement_locale"

    change_table :budget_translations, bulk: true do |t|
      t.string :involvement_next_title
      t.text :involvement_next_text
      t.string :involvement_next_link_text
      t.string :involvement_next_link_url
    end
  end
end