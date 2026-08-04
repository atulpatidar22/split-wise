module PacksHelper
  def safe_stylesheet_pack_tag(*args, **kwargs)
    stylesheet_pack_tag(*args, **kwargs)
  rescue StandardError => e
    Rails.logger.warn("stylesheet_pack_tag skipped: #{e.class}: #{e.message}")
    nil
  end

  def safe_javascript_pack_tag(*args, **kwargs)
    javascript_pack_tag(*args, **kwargs)
  rescue StandardError => e
    Rails.logger.warn("javascript_pack_tag skipped: #{e.class}: #{e.message}")
    nil
  end
end
