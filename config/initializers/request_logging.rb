# Log every request before HostAuthorization so Railway 502s are diagnosable.
if ENV["RAILWAY_ENVIRONMENT"].present? || ENV["RAILS_LOG_REQUESTS"].present?
  Rails.application.config.middleware.insert_before 0, Class.new {
    def initialize(app)
      @app = app
    end

    def call(env)
      Rails.logger.info("[REQ] #{env['REQUEST_METHOD']} #{env['PATH_INFO']} Host=#{env['HTTP_HOST']}")
      status, headers, body = @app.call(env)
      Rails.logger.info("[RES] #{env['REQUEST_METHOD']} #{env['PATH_INFO']} -> #{status}")
      [status, headers, body]
    rescue StandardError => e
      Rails.logger.error("[REQ ERROR] #{env['REQUEST_METHOD']} #{env['PATH_INFO']} #{e.class}: #{e.message}")
      raise
    end
  }
end
