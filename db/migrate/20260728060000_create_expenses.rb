class CreateExpenses < ActiveRecord::Migration[8.1]
  def change
    create_table :expenses do |t|
      t.references :payer, null: false, foreign_key: { to_table: :users }
      t.string :description, null: false, default: ""
      t.decimal :tax_percent, precision: 8, scale: 4, null: false, default: 0
      t.decimal :tip_percent, precision: 8, scale: 4, null: false, default: 0

      t.timestamps
    end
  end
end
