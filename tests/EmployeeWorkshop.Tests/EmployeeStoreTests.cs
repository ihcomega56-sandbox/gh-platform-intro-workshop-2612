using EmployeeWorkshop.Services;

namespace EmployeeWorkshop.Tests;

public class EmployeeStoreTests
{
    [Fact]
    public void SeedDataContainsEmployeesAndRequests()
    {
        var store = new EmployeeStore();
        Assert.NotEmpty(store.GetEmployees());
        Assert.All(store.GetRequests(), request =>
            Assert.Contains(store.GetEmployees(), employee => employee.Id == request.EmployeeId));
    }

    [Fact]
    public void SeedDataCannotBeModifiedThroughReturnedCollection()
    {
        var store = new EmployeeStore();
        var employees = Assert.IsAssignableFrom<IList<Employee>>(store.GetEmployees());
        Assert.Throws<NotSupportedException>(() => employees.Add(new Employee(4, "仮名", "開発")));
    }
}
