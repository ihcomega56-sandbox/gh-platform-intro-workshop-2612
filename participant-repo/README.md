# 社員管理アプリ

GitHub Copilot ハンズオンで使用する ASP.NET Core アプリです。ハンズオン手順は講師から案内された教材を参照してください。

## 起動とテスト

.NET 10 SDK をインストールし、このリポジトリのルートで実行します。

```sh
dotnet restore EmployeeWorkshop.sln
dotnet build EmployeeWorkshop.sln --no-restore
dotnet test EmployeeWorkshop.sln --no-build --no-restore
dotnet run --project example/EmployeeWorkshop.csproj
```

ブラウザーで `http://localhost:5244` を開きます。ポートが使用中なら `dotnet run --project example/EmployeeWorkshop.csproj --no-launch-profile --urls http://localhost:5099` とし、`http://localhost:5099` を開いてください。停止は `Ctrl+C` です。

アプリに認証機能はなく、データは再起動で消えます。実在する社員情報や秘密情報を入力しないでください。初期状態には演習用の意図的な欠陥があるため、ハンズオン第3章で修正・確認するまで Azure に公開しないでください。
