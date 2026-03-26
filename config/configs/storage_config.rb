class StorageConfig < ApplicationConfig
  attr_config :bucket, :region, :access_key_id, :secret_access_key
end
