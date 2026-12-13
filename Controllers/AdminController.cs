using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Infrastructure;
using DeptPick.DTO;
using DeptPick.Services; 
using System.Threading.Tasks;
using Microsoft.EntityFrameworkCore;


namespace DeptPick.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class AdminController:ControllerBase
    {
        private readonly DBCONTEXTcs _context;
        private readonly TokenService _service;
        

        public AdminController(DBCONTEXTcs context, TokenService service)
        {
            _context = context;
            _service = service;
        }
        [HttpPost("login")]
        public async Task< IActionResult> Login_Admin(AdmainLoginDto admin)
        {
            if (ModelState.IsValid)
            {
                var Admin = await _context.AdminUsers.
                    FirstOrDefaultAsync(e => e.Email == admin.Email);

                if (Admin == null)
                {
                    return BadRequest(new { message = "Invalid Email or Password" });
                }
                bool isPasswordValid = BCrypt.Net.BCrypt.Verify(admin.Password, Admin.PasswordHash);

                if (!isPasswordValid)
                {
                    return Unauthorized(new { message = "Invalid Email or Password." });
                }
                var token = _service.CreateToken(
                    Admin.Id,
                    Admin.Email,
                    Admin.FullName,
                    Admin.Role,
                    Admin.CollageId
                );
                return Ok(new
                {
                    token = token,
                    admin = new
                    {
                        Admin.Id,
                        Admin.FullName
                        
                    },
                    message = "Login successful"
                });

                
            }
            else
            {
                return BadRequest(ModelState);
            }
        }
    }
}
