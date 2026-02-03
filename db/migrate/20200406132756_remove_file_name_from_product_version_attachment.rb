# frozen_string_literal: true

class RemoveFileNameFromProductVersionAttachment < ActiveRecord::Migration[6.0]
  def change
    remove_column :product_version_attachments, :name
  end
end
