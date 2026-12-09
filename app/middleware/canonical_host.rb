# www.findjeesauce.com → findjeesauce.com (301), so search engines see one
# site. Set CANONICAL_HOST; unset (dev) = no-op. Only the www alias redirects:
# any other host is rejected earlier by Rails' host authorization.
class CanonicalHost
  def initialize(app)
    @app = app
    @host = ENV["CANONICAL_HOST"].presence
  end

  def call(env)
    request = Rack::Request.new(env)
    if @host && request.host == "www.#{@host}"
      # This answers before Rails' own SSL middleware, so the redirect carries
      # the HSTS header itself (same value force_ssl sends).
      [ 301, { "location" => "https://#{@host}#{request.fullpath}", "content-type" => "text/plain",
               "strict-transport-security" => "max-age=63072000; includeSubDomains" }, [ "Moved" ] ]
    else
      @app.call(env)
    end
  end
end
