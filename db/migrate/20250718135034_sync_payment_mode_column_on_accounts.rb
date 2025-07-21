class SyncPaymentModeColumnOnAccounts < ActiveRecord::Migration[7.2]
  def change
    # 1) Rename old → new if staging/prod still has stripe_payment_mode
    if column_exists?(:accounts, :stripe_payment_mode)
      rename_column :accounts, :stripe_payment_mode, :payment_mode
      # Preserve default and NOT NULL constraint
      change_column_default :accounts, :payment_mode, from: nil, to: "test"
      change_column_null    :accounts, :payment_mode, false

    # 2) Else add payment_mode in local where neither column exists
    elsif !column_exists?(:accounts, :payment_mode)
      add_column :accounts, :payment_mode, :string,
        default: "test", null: false, if_not_exists: true
      # (Rails ≥ 6.1 supports if_not_exists to silently skip if already added) :contentReference[oaicite:1]{index=1}
    end
  end
end
