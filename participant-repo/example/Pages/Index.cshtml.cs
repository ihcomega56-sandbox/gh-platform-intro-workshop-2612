using EmployeeWorkshop.Services;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace EmployeeWorkshop.Pages;

public class IndexModel(EmployeeStore store) : PageModel
{
    public IReadOnlyList<Employee> Employees { get; private set; } = [];

    public void OnGet() => Employees = store.GetEmployees();
}
