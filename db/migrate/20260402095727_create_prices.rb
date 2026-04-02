class CreatePrices < ActiveRecord::Migration[7.1]
  def change
    create_table :prices do |t|
      t.string :symbol
      t.decimal :price, precision: 15, scale: 2
      t.datetime :last_updated_at
      t.timestamps
    end
  end
end
