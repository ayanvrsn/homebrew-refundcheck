class Refundcheck < Formula
  desc "Check Zcash refund privacy before deposit and audit recorded refunds"
  homepage "https://github.com/ayanvrsn/refundcheck"
  url "https://codeload.github.com/ayanvrsn/refundcheck/tar.gz/refs/tags/v1.1.1"
  version "1.1.1"
  sha256 "39f738d8db406d6966afc901c39445996488cd109534fd024fee95575e9d541b"

  depends_on "node@22"
  depends_on "python@3.12"

  def install
    libexec.install "refund_check.py", "providers.json", "index.html", "probes", "evidence", "examples"
    doc.install "README.md", "README.en.md", "CHANGELOG.md"
    (bin/"refundcheck").write <<~SH
      #!/bin/sh
      export PYTHONDONTWRITEBYTECODE=1
      export REFUND_NODE="${REFUND_NODE:-#{Formula["node@22"].opt_bin}/node}"
      exec "#{Formula["python@3.12"].opt_bin}/python3.12" "#{libexec}/refund_check.py" "$@"
    SH
  end

  test do
    ENV["REFUNDCHECK_OFFLINE"] = "1"
    assert_equal "RefundCheck #{version}", shell_output("#{bin}/refundcheck --version").strip
    %w[preflight audit demo].each do |command|
      assert_match "refundcheck #{command}", shell_output("#{bin}/refundcheck #{command} --help")
    end
    assert_match "REFUNDCHECK_OFFLINE=1",
                 shell_output("#{bin}/refundcheck audit --promise #{libexec}/examples/tidepool-promise.json 2>&1", 2)
    assert_match "PROMISE_WARNING_CONFIRMED", shell_output("#{bin}/refundcheck demo --preset refund-replay --json")
    assert_match "TRANSPARENT_ADDRESS", shell_output("#{bin}/refundcheck demo --preset transparent-quote --json", 1)
  end
end
