{
  runCommand,
  ael,
}:

runCommand "ael-smoke"
  {
    nativeBuildInputs = [ ael ];
    env.AEL_NO_DAEMON = "1";
  }
  ''
    ael init --name smoke
    cat > .ael/system.k <<'EOF'
    import ael

    ael.Component("smoke") {
        title = "検証用コンポーネント"
        statement = "組み込みスキーマが読み込めることを確認します。"
        external = True
    }
    EOF
    ael check --yes --strict --json > report.json
    grep -q '"entities": 1' report.json
    mkdir -p "$out"
    cp report.json "$out/report.json"
  ''
