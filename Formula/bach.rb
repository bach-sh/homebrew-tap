class Bach < Formula
  desc "Testing framework for developing cross-platform Bash unit tests"
  homepage "https://bach.sh"
  url "https://github.com/bach-sh/bach/archive/refs/tags/0.7.2.tar.gz"
  sha256 "812646ba43d43a272fc531f8fdb33e7b1244266d2a4a26c3d47de6d57a4a517b"
  license "MPL-2.0"

  depends_on "bash"

  def install
    bin.install "bach.sh"
    # The script is meant to be sourced, not executed.
    # We remove the executable permission.
    chmod 0644, bin/"bach.sh"
  end

  def caveats
    <<~EOS
      This formula provides the bach.sh testing framework script.

      IMPORTANT: This script is not meant to be used directly in your interactive shell.
      It should only be sourced from within your Bash test files.

      Example bash test file (`my_tests.sh`):

      ```
      #!/usr/bin/env bash
      source bach.sh

      test-example() {
        @mock id -u === @out 0
        if [[ "$(id -u)" -eq 0 ]]; then
          ls /root
        fi
      }
      test-example-assert() {
        ls /root
      }
      ```
    EOS
  end

  test do
    (testpath/"test.sh").write <<~SH
      #!/usr/bin/env bash
      source bach.sh
      test-bach() { project_root=/tmp; ls "$project_root"/foobar; }
      test-bach-assert() { ls /tmp/foobar; }
    SH

    # When `test.sh` is executed after sourcing bach.sh,
    # the bach framework automatically discovers and runs the tests.
    output = shell_output("bash #{testpath}/test.sh")

    # Check for the TAP (Test Anything Protocol) output that signifies success.
    assert_match "1..1", output
    assert_match "ok 1 - bach", output
  end
end
