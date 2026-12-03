namespace EmployeeWorkshop.Services;

public record Employee(int Id, string Name, string Department);
public record AccessRequest(int Id, int EmployeeId, string SystemName, string Status);

public class EmployeeStore
{
    private readonly Employee[] employees =
    [
        new(1, "山田 はな", "営業"),
        new(2, "佐藤 そら", "開発"),
        new(3, "鈴木 かい", "人事")
    ];

    private readonly AccessRequest[] requests =
    [
        new(1, 1, "経費精算", "申請済み")
    ];

    public IReadOnlyList<Employee> GetEmployees() => Array.AsReadOnly(employees);
    public IReadOnlyList<AccessRequest> GetRequests() => Array.AsReadOnly(requests);
}
