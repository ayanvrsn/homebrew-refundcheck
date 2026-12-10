class Refundcheck < Formula
  desc "Check Zcash refund privacy before deposit and audit recorded refunds"
  homepage "https://github.com/ayanvrsn/refundcheck"
  url "https://codeload.github.com/ayanvrsn/refundcheck/tar.gz/refs/tags/v1.1.0"
  version "1.1.0"
  sha256 "ae4e4bd9f2ffcf9d6507d437eea10461c94141c1e036fe30a503cd7bab9e496c"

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
    assert_match "PROMISE_WARNING_CONFIRMED", shell_output("#{bin}/refundcheck demo --preset refund-replay --json")
    assert_match "TRANSPARENT_ADDRESS", shell_output("#{bin}/refundcheck demo --preset transparent-quote --json", 1)
  end
end
