using EmployeeWorkshop.Pages;
using EmployeeWorkshop.Services;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace EmployeeWorkshop.Tests;

public class RequestDetailTests
{
    [Fact]
    public void ExistingRequestShowsItsDetailsAndEmployee()
    {
        var store = new EmployeeStore();
        var request = Assert.Single(store.GetRequests());
        var model = new RequestDetailModel(store);

        Assert.IsType<PageResult>(model.OnGet(request.Id));
        Assert.Equal(request, model.RequestDetail);
        Assert.Equal(request.EmployeeId, model.Employee?.Id);
    }

    [Fact]
    public void UnknownRequestReturnsNotFound()
    {
        var model = new RequestDetailModel(new EmployeeStore());

        Assert.IsType<NotFoundResult>(model.OnGet(-1));
    }
}
