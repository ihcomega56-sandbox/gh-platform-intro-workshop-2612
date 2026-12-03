using EmployeeWorkshop.Services;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace EmployeeWorkshop.Pages;

public class RequestDetailModel(EmployeeStore store) : PageModel
{
    public AccessRequest RequestDetail { get; private set; } = null!;
    public Employee? Employee { get; private set; }

    public IActionResult OnGet(int id)
    {
        var request = store.GetRequests().FirstOrDefault(request => request.Id == id);
        if (request is null)
        {
            return NotFound();
        }

        RequestDetail = request;
        Employee = store.GetEmployees().FirstOrDefault(employee => employee.Id == request.EmployeeId);
        return Page();
    }
}
