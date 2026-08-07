require 'cgi'
require 'digest'
require 'json'

class ImageKit
  def initialize(url, options = {}, api_key = nil)
    @url = url
    @options = options
    @api_key = api_key
  end

  def to_s
    "https://api.imagekit.co/screenshot?#{query_string}"
  end

  class << self
    attr_accessor :api_key
  end

  private

  def query_string
    params_without_hash.merge('hash' => hash).map do |k, v|
      "#{CGI.escape(k)}=#{CGI.escape(v)}"
    end.join('&')
  end

  def hash
    Digest::MD5.hexdigest JSON.generate(params_without_hash) + (ImageKit.api_key || @api_key).to_s
  end

  # Build a stable, alphabetical param map so HTTP clients that reorder query
  # strings (notably Faraday) still produce a URL whose hash validates.
  def params_without_hash
    params = {}
    @options.each do |key, value|
      string = value.to_s
      next if string.strip.empty?

      params[key.to_s] = string
    end
    params['url'] = @url.to_s
    params.sort.to_h
  end
end
