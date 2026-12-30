#!/usr/bin/env ruby
# frozen_string_literal: true

# Refresh Formula/*.rb version and sha256 fields from each project's latest GitHub release.
# Reads checksums.txt from the release; fails loudly when a release or asset is missing.

require "json"
require "net/http"
require "uri"

FORMULAE = {
  "agent-detect" => %w[agent-detect-macos-aarch64 agent-detect-linux-aarch64 agent-detect-linux-x86_64],
  "ai-export" => %w[ai-export-macos-aarch64 ai-export-linux-aarch64 ai-export-linux-x86_64]
}.freeze

REPO_ROOT = File.expand_path("..", __dir__)

def http_get(url, redirects = 5)
  raise "too many redirects for #{url}" if redirects <= 0

  uri = URI(url)
  http = Net::HTTP.new(uri.host, uri.port)
  http.use_ssl = uri.scheme == "https"
  request = Net::HTTP::Get.new(uri)
  request["User-Agent"] = "bevry-vibes-homebrew-tap"
  request["Accept"] = "application/vnd.github+json"
  request["X-GitHub-Api-Version"] = "2022-11-28"
  token = ENV["GITHUB_TOKEN"]
  request["Authorization"] = "Bearer #{token}" if token && !token.empty?

  response = http.request(request)
  case response
  when Net::HTTPSuccess
    response.body
  when Net::HTTPRedirection
    location = response["location"]
    raise "redirect without Location from #{url}" unless location

    http_get(URI.join(url, location).to_s, redirects - 1)
  else
    raise "GET #{url} failed: #{response.code} #{response.message}"
  end
end

def fetch_checksums(repo, tag, assets)
  text = http_get("https://github.com/bevry-vibes/#{repo}/releases/download/#{tag}/checksums.txt")
  checksums = {}
  text.each_line do |line|
    stripped = line.strip
    next if stripped.empty?

    match = stripped.match(/\A([0-9a-f]{64})\s+(\S+)\z/)
    raise "unexpected checksums.txt line: #{line.inspect}" unless match

    checksums[match[2]] = match[1]
  end
  missing = assets - checksums.keys
  raise "#{repo} #{tag} checksums.txt is missing #{missing.join(', ')}" unless missing.empty?

  checksums
end

def update_formula(name, assets)
  release = JSON.parse(http_get("https://api.github.com/repos/bevry-vibes/#{name}/releases/latest"))
  tag = release.fetch("tag_name")
  checksums = fetch_checksums(name, tag, assets)
  path = File.join(REPO_ROOT, "Formula", "#{name}.rb")
  original = File.read(path)
  updated = original.dup

  version_pattern = /^(\s*version ")[^"]*(".*)$/
  raise "#{path}: version line not found" unless updated.match?(version_pattern)

  updated = updated.sub(version_pattern) { "#{Regexp.last_match(1)}#{tag}#{Regexp.last_match(2)}" }

  assets.each do |asset|
    sha = checksums.fetch(asset)
    pattern = /(url "#\{base\}\/#{Regexp.escape(asset)}"\s*\n\s*sha256 ")([0-9a-f]{64})(")/
    raise "#{path}: url/sha256 block not found for #{asset}" unless updated.match?(pattern)

    updated = updated.sub(pattern) { "#{Regexp.last_match(1)}#{sha}#{Regexp.last_match(3)}" }
  end

  if updated == original
    puts "#{name}: current at #{tag}"
  else
    File.write(path, updated)
    puts "#{name}: updated to #{tag}"
  end
end

FORMULAE.each do |name, assets|
  update_formula(name, assets)
end
