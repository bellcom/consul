class AddInvolvementNextLabelToBudgets < ActiveRecord::Migration[7.2]
  def change
    add_column :budget_translations, :involvement_next_label, :string
  end
end
