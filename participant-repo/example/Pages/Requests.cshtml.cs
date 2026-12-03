using EmployeeWorkshop.Services;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace EmployeeWorkshop.Pages;

public class RequestsModel(EmployeeStore store) : PageModel
{
    public IReadOnlyList<AccessRequest> Requests { get; private set; } = [];

    public void OnGet() => Requests = store.GetRequests();
}
