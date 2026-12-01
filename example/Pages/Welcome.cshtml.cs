using Microsoft.AspNetCore.Mvc.RazorPages;

namespace EmployeeWorkshop.Pages;

public class WelcomeModel : PageModel
{
    public string Name { get; private set; } = "";

    public void OnGet(string? name) => Name = name ?? "";
}
