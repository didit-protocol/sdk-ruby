# frozen_string_literal: true

require "json"
require "open3"
require "rbconfig"
require "tmpdir"
require "yaml"

# Runs .github/scripts/spec-sync-ready.sh under bash with a stand-in `gh` that replays
# fixtures/spec_sync_ready_gh.json (synthetic responses shaped like GitHub's) and only logs
# `gh pr ready`. Nothing touches the network.
module SpecSyncReady
  ROOT = File.expand_path("../..", __dir__)
  SCRIPT = File.join(ROOT, ".github/scripts/spec-sync-ready.sh")
  WORKFLOW = File.join(ROOT, ".github/workflows/spec-sync.yml")
  FIXTURE_PATH = File.join(__dir__, "fixtures/spec_sync_ready_gh.json")
  FIXTURE = JSON.parse(File.read(FIXTURE_PATH)).freeze
  REPO = FIXTURE.fetch("repository")

  # Answers only the exact commands the script runs; anything else exits 99.
  GH_STUB = <<~'RUBY'
    require "json"
    fixture = JSON.parse(File.read(ENV.fetch("GH_FIXTURE")))
    repo = fixture.fetch("repository")
    args = ARGV

    def reply(response)
      $stdout.write(response.fetch("stdout", ""))
      $stderr.write(response.fetch("stderr", ""))
      exit(response.fetch("exit", 0))
    end

    fixture.fetch("pull_requests").each do |number, kase|
      if args == ["pr", "view", number, "--repo", repo, "--json", "isDraft,author",
                  "--jq", '"\(.isDraft) \(.author.login)"']
        reply(kase.fetch("view"))
      end
      if args == ["api", "--paginate", "repos/#{repo}/issues/#{number}/timeline?per_page=100"]
        timeline = kase.fetch("timeline")
        if timeline.key?("pages")
          timeline["pages"].each { |page| $stdout.puts(JSON.generate(page)) }
          exit(0)
        end
        reply(timeline)
      end
      next unless args == ["pr", "ready", number, "--repo", repo]

      File.open(ENV.fetch("GH_READY_LOG"), "a") { |log| log.puts(args.join(" ")) }
      reply(kase.fetch("ready", {}))
    end
    warn("no recorded response for: gh #{args.join(" ")}")
    exit(99)
  RUBY

  module_function

  # Returns the exit status, the output and the logged `gh pr ready` calls.
  def run(number)
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, "gh.rb"), GH_STUB)
      gh = File.join(dir, "gh")
      File.write(gh, %(#!/bin/sh\nexec "#{RbConfig.ruby}" "#{File.join(dir, "gh.rb")}" "$@"\n))
      File.chmod(0o755, gh)
      log = File.join(dir, "ready.log")
      env = { "PATH" => "#{dir}#{File::PATH_SEPARATOR}#{ENV.fetch("PATH")}", "GITHUB_REPOSITORY" => REPO,
              "GH_FIXTURE" => FIXTURE_PATH, "GH_READY_LOG" => log }
      output, status = Open3.capture2e(env, "bash", SCRIPT, number)
      [status.exitstatus, output, File.exist?(log) ? File.readlines(log, chomp: true) : []]
    end
  end
end

# A failed sync publishes a draft; a later sync whose checks pass clears it only when the sync
# made it, and .github/workflows/spec-sync.yml runs the script only for that.
RSpec.describe "spec-sync-ready.sh" do
  SpecSyncReady::FIXTURE.fetch("pull_requests").each do |number, kase|
    it "##{number}: #{kase.fetch("case")} -> #{kase.fetch("expect")}" do
      code, output, calls = SpecSyncReady.run(number)
      expect(output).not_to include("no recorded response")
      ready_call = ["pr ready #{number} --repo #{SpecSyncReady::REPO}"]
      case kase.fetch("expect")
      when "ready" then expect([code, calls]).to eq([0, ready_call]), output
      when "left" then expect([code, calls]).to eq([0, []]), output
      when "fail" then expect([code.zero?, calls]).to eq([false, []]), output
      when "fail-after-ready" then expect([code.zero?, calls]).to eq([false, ready_call]), output
      else raise "unknown expectation #{kase["expect"]}"
      end
    end
  end

  it "covers each decision, including the sync's own conversions" do
    cases = SpecSyncReady::FIXTURE.fetch("pull_requests").values.to_h { |kase| [kase["case"], kase["expect"]] }
    expect(cases).to include(
      "draft SPEC_SYNC_TOKEN opened, labelled by the workflow token" => "ready",
      "draft SPEC_SYNC_TOKEN opened, no workflow label" => "left",
      "converted only by the automation after a failed sync" => "ready",
      "automation conversion, then a later maintainer conversion" => "left",
      "automation conversion, then a maintainer's on the second page" => "left",
      "timeline lookup fails on a known draft" => "fail",
      "timeline lookup returns an empty object" => "fail"
    )
  end

  describe "the publish job of .github/workflows/spec-sync.yml" do
    let(:steps) { YAML.safe_load_file(SpecSyncReady::WORKFLOW, aliases: true).dig("jobs", "publish", "steps") }
    let(:publish) do
      steps.find { |step| step["name"] == "Publish the sync branch and open or update the pull request" }
    end
    let(:run) { publish.fetch("run") }

    it "converts to a draft and labels a new draft with the workflow token" do
      expect(publish.dig("env", "ACTIONS_TOKEN")).to eq("${{ github.token }}")
      expect(run).to include('GH_TOKEN="$ACTIONS_TOKEN" gh pr ready "$PR" --undo')
      expect(run).to include('GH_TOKEN="$ACTIONS_TOKEN" gh label create spec-sync-created-draft')
      label = run.index('GH_TOKEN="$ACTIONS_TOKEN" gh pr edit "${url##*/}"')
      expect(label).to be > run.index('url="$(gh pr create')
      expect(run[label..]).to start_with(
        "GH_TOKEN=\"$ACTIONS_TOKEN\" gh pr edit \"${url##*/}\" --repo \"$GITHUB_REPOSITORY\" \\\n" \
        "      --add-label spec-sync-created-draft"
      )
    end

    it "clears a draft only through the script, and only in rebuild mode" do
      expect(run).to include(
        "elif [ \"$want_draft\" = false ] && [ \"$is_draft\" = true ] && [ \"$MODE\" = rebuild ]; then\n" \
        "  # Only a draft a failed sync made; a maintainer's draft is kept.\n" \
        "  bash .github/scripts/spec-sync-ready.sh \"$PR\"\n"
      )
      expect(run.scan(/gh pr ready "\$PR"(?! --undo)/)).to be_empty
    end

    it "still fails the run when a check failed" do
      expect(steps.last).to include(
        "name" => "Fail the run when a check failed", "if" => "needs.sync.outputs.failed == 'true'"
      )
      expect(steps.last["run"]).to include("exit 1")
    end
  end
end
