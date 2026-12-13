using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using DeptPick.DTOs;
using System.Linq;
using System.Threading.Tasks;

namespace DeptPick.Controllers
{
    [ApiController]
    [Route("api/admin/students")]
    [Authorize(Roles = "Admin")]
    public class AdminStudentsController : ControllerBase
    {
        private readonly DBCONTEXTcs _context;

        public AdminStudentsController(DBCONTEXTcs context)
        {
            _context = context;
        }

        [HttpGet]
        public async Task<IActionResult> GetStudents([FromQuery] string? search, [FromQuery] string? status)
        {
            // 1. التأكد إن التسجيل مقفول
            var activePeriod = await _context.RegistrationPeriods
                .FirstOrDefaultAsync(r => r.IsActive == true);

            if (activePeriod == null || !activePeriod.IsClosed)
            {
                return BadRequest(new { message = "Registration is still open. You must close it to view the locked data." });
            }

            // 2. بناء الاستعلام
            var query = from s in _context.Students
                        join sub in _context.PreferenceSubmissions
                            on s.Id equals sub.StudentId into studentSubs
                        from sub in studentSubs
                            .Where(x => x.RegistrationPeriodId == activePeriod.Id)
                            .DefaultIfEmpty() // Left Join عشان الطلاب اللي ملهمش Submission يظهروا
                        select new
                        {
                            Student = s,
                            Submission = sub
                        };

            // 3. فلترة البحث
            if (!string.IsNullOrEmpty(search))
            {
                query = query.Where(x => x.Student.FullName.Contains(search) ||
                                         x.Student.UniversityId.Contains(search));
            }

            // 4. تحويل البيانات للـ DTO
            var students = await query
                .OrderByDescending(x => x.Student.CumulativeGpa)
                .Select(x => new StudentAdminDto
                {
                    Id = x.Student.Id,
                    FullName = x.Student.FullName,
                    UniversityId = x.Student.UniversityId,
                    CumulativeGpa = x.Student.CumulativeGpa,

                    // الحالة بناءً على الـ Submission
                    Status = x.Submission == null ? "Not Started" :
                             x.Submission.Status == 1 ? "Confirmed" : "Draft",

                    Program = x.Student.College.Name
                })
                .ToListAsync();

            // 5. فلترة بالحالة
            if (!string.IsNullOrEmpty(status))
            {
                students = students.Where(s => s.Status.Equals(status, System.StringComparison.OrdinalIgnoreCase)).ToList();
            }

            return Ok(students);
        }
    }
}