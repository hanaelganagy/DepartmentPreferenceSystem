using DeptPick.DTO;
using DeptPick.DTOs;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Linq;
using System.Threading.Tasks;

namespace DeptPick.Controllers
{
    [ApiController]
    [Route("api/admin/applications")]
    [Authorize(Roles = "Admin")] 
    public class AdminApplicationsController : ControllerBase
    {
        private readonly DBCONTEXTcs _context;

        public AdminApplicationsController(DBCONTEXTcs context)
        {
            _context = context;
        }

        [HttpGet]
        public async Task<IActionResult> GetApplications([FromQuery] string? search, [FromQuery] string? status)
        {
            var activePeriod = await _context.RegistrationPeriods
                .FirstOrDefaultAsync(r => r.IsActive == true);

            if (activePeriod == null || !activePeriod.IsClosed)
            {
                return BadRequest(new
                { message = "Registration is still open. You must close it to view the locked data." });
            }

            
            var query = _context.PreferenceSubmissions
                .Include(p => p.Student)
                .Include(p => p.StudentPreferences)
                    .ThenInclude(sp => sp.Department)
                .Where(p => p.RegistrationPeriodId == activePeriod.Id)
                .AsQueryable();

            
            if (!string.IsNullOrEmpty(search))
            {
                query = query.Where(p => p.Student.FullName.Contains(search) ||
                                         p.Student.UniversityId.Contains(search));
            }

            
            var applications = await query
                .OrderByDescending(p => p.Student.CumulativeGpa)
                .Select(p => new ApplicationDto
                {
                    Id = p.Id, 
                    FullName = p.Student.FullName,
                    UniversityId = p.Student.UniversityId,
                    CumulativeGpa = p.Student.CumulativeGpa,

                    
                    Status = p.Status == 1 ? "Confirmed" : "Draft",

                    
                    Preferences = string.Join(" → ", p.StudentPreferences
                        .OrderBy(sp => sp.Priority)
                        .Select(sp => sp.Department.Code))
                })
                .ToListAsync();

            
            if (!string.IsNullOrEmpty(status))
            {
                applications = applications
                    .Where(a => a.Status.Equals(status, System.StringComparison.OrdinalIgnoreCase))
                    .ToList();
            }

            return Ok(applications);
        }
    }
}