class AddSecondaryPhaseLinkToBudgetPhases < ActiveRecord::Migration[7.2]
  def change
    change_table :budget_phase_translations, bulk: true do |t|
      t.string :secondary_link_text
      t.string :secondary_link_url
    end
  end
end
