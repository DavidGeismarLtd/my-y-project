    class AddEncryptedColumnsForCanvasInstructureToGlobalConfigs < ActiveRecord::Migration[6.0]
      def change
        add_column :global_configs, :canvas_instructure_base_url, :string
        add_column :global_configs, :default_canvas_instructure_account_id, :string
      end
    end
