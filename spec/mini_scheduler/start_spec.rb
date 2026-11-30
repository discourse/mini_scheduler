# frozen_string_literal: true

describe MiniScheduler do
  describe ".start" do
    it "does not keep the process alive when a tick raises while the process exits" do
      script = <<~RUBY
        require "mini_scheduler"

        class MiniScheduler::Manager
          def self.discover_queues = ["default"]
          def initialize(**) = nil

          def tick
            sleep 1
          ensure
            Thread.new {}
          end
        end

        MiniScheduler.job_exception_handler {}
        MiniScheduler.start
        sleep 0.1
      RUBY

      pid = Process.spawn(RbConfig.ruby, "-I", File.expand_path("../../lib", __dir__), "-e", script)
      _, status = Timeout.timeout(5) { Process.wait2(pid) }
      expect(status).to be_success
    ensure
      Process.kill("KILL", pid) if pid && !status
    end
  end
end
