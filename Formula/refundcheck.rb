class Refundcheck < Formula
  desc "Check Zcash refund privacy before deposit and audit recorded refunds"
  homepage "https://github.com/ayanvrsn/refundcheck"
  url "https://codeload.github.com/ayanvrsn/refundcheck/tar.gz/refs/tags/v1.1.4"
  version "1.1.4"
  sha256 "1fbb09cacdd15feea9213e8f7ffda6ea38e1e033c5370e17eededcb0c4055b28"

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
    assert_match "--inbound-txid", shell_output("#{bin}/refundcheck audit --help")
    assert_match "Укажите TXID депозита", shell_output("#{bin}/refundcheck audit --provider maya-mainnet 2>&1", 2)
    assert_match "Выберите источник котировки.", shell_output("#{bin}/refundcheck preflight 2>&1", 2)
    assert_match "TRANSPARENT_ADDRESS",
                 shell_output("#{bin}/refundcheck preflight --quote #{libexec}/examples/new-unfunded-quote.json " \
                              "--require shielded --json", 1)
    assert_match "REFUNDCHECK_OFFLINE=1",
                 shell_output("#{bin}/refundcheck audit --promise #{libexec}/examples/tidepool-promise.json 2>&1", 2)
    assert_match "PROMISE_WARNING_CONFIRMED", shell_output("#{bin}/refundcheck demo --preset refund-replay --json")
    assert_match "TRANSPARENT_ADDRESS", shell_output("#{bin}/refundcheck demo --preset transparent-quote --json", 1)
  end
end
