class AppConfig < ApplicationConfig
  attr_config :host, port: 3000

  def ssl?
    port.to_i == 443
  end

  def asset_host
    proto = ssl? ? "https://" : "http://"
    "#{proto}#{host}"
  end
end
