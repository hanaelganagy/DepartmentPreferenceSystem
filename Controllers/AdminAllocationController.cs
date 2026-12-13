using DeptPick.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System;
using System.Linq;
using System.Threading.Tasks;

namespace DeptPick.Controllers
{
    [ApiController]
    [Route("api/admin/allocation")]
    [Authorize(Roles = "Admin")]
    public class AdminAllocationController : ControllerBase
    {
        private readonly AllocationService _allocationService;
        private readonly DBCONTEXTcs _context;
        private readonly NotificationService _notificationService;

        public AdminAllocationController(
            AllocationService allocationService,
            DBCONTEXTcs context,
            NotificationService notificationService)
        {
            _allocationService = allocationService;
            _context = context;
            _notificationService = notificationService;
        }

        // 1. تشغيل التوزيع
        [HttpPost("run")]
        public async Task<IActionResult> RunAllocation()
        {
            var adminIdClaim = User.FindFirst(System.Security.Claims.ClaimTypes.NameIdentifier)?.Value;
            if (string.IsNullOrEmpty(adminIdClaim))
                return Unauthorized(new { message = "Admin ID not found in token." });

            int adminId = int.Parse(adminIdClaim);
            var result = await _allocationService.RunAllocationAsync(adminId);

            // لو الـ Service رجعت رسالة خطأ (مثلاً التسجيل مفتوح)
            if (result.Contains("must be closed") || result.Contains("No confirmed applications"))
                return BadRequest(new { message = result });

            return Ok(new { message = result });
        }

        // 2. نشر النتائج للطلاب (Publish)
        [HttpPost("publish")]
        public async Task<IActionResult> PublishResults()
        {
            var round = await _context.AllocationRounds
                .OrderByDescending(r => r.Id)
                .FirstOrDefaultAsync();

            if (round == null)
                return NotFound(new { message = "No allocation round found. Please run allocation first." });

            if (round.Status == 2) // Published
                return BadRequest(new { message = "Results are already published." });

            round.Status = 2; // Published
            round.PublishedAt = DateTime.UtcNow;

            var results = await _context.AllocationResults
                .Where(ar => ar.AllocationRoundId == round.Id)
                .ToListAsync();

            foreach (var result in results)
            {
                var student = await _context.Students.FindAsync(result.StudentId);
                if (student != null)
                {
                    student.RegistrationStatus = result.IsUnallocated ? 4 : 3;
                }

                var body = result.IsUnallocated
                    ? "Unfortunately, you were not allocated to any department. Please contact administration."
                    : "Congratulations! Your department allocation results are now available. Open DeptPick to view your assigned department.";

                await _notificationService.SendNotificationAsync(
                    result.StudentId,
                    "Allocation Results Published",
                    body,
                    2);
            }

            await _context.SaveChangesAsync();

            return Ok(new { message = "Results published successfully. Notifications sent to students." });
        }

        // 3. عرض النتائج (الجدول الكامل)
        [HttpGet("results")]
        public async Task<IActionResult> GetResults()
        {
            var round = await _context.AllocationRounds
                .OrderByDescending(r => r.Id)
                .FirstOrDefaultAsync();

            if (round == null)
                return NotFound(new { message = "No allocation round found." });

            var results = await _context.AllocationResults
                .Include(ar => ar.Student)
                .Include(ar => ar.Department)
                .Where(ar => ar.AllocationRoundId == round.Id)
                .OrderByDescending(ar => ar.GpaSnapshot)
                .Select(ar => new
                {
                    StudentName = ar.Student.FullName,
                    UniversityId = ar.Student.UniversityId,
                    Gpa = ar.GpaSnapshot,
                    DepartmentCode = ar.Department != null ? ar.Department.Code : "Unallocated",
                    IsUnallocated = ar.IsUnallocated,
                    PreferenceRank = ar.AcceptedPreferencePriority
                })
                .ToListAsync();

            return Ok(new
            {
                RoundNumber = round.RoundNumber,
                TotalStudents = round.TotalStudents,
                TotalAllocated = results.Count(r => !r.IsUnallocated),
                TotalUnallocated = results.Count(r => r.IsUnallocated),
                Results = results
            });
        }

        // 4. المعاينة (البيانات اللي تظهر في التابات)
        [HttpGet("preview")]
        public async Task<IActionResult> GetAllocationPreview()
        {
            var round = await _context.AllocationRounds
                .OrderByDescending(r => r.Id)
                .FirstOrDefaultAsync();

            if (round == null)
                return NotFound(new { message = "No allocation round found. Please run allocation first." });

            var results = await _context.AllocationResults
                .Include(ar => ar.Student)
                .Include(ar => ar.Department)
                .Where(ar => ar.AllocationRoundId == round.Id)
                .OrderByDescending(ar => ar.GpaSnapshot)
                .ToListAsync();

            var departments = await _context.Departments.Where(d => d.CollegeId == 1).ToListAsync();

            var previewData = departments.Select(dept => new
            {
                DepartmentId = dept.Id,
                DepartmentName = dept.Name,
                Code = dept.Code,

                Capacity = dept.Id == 1 ? round.CsCapacity :
                           dept.Id == 2 ? round.ItCapacity : round.IsCapacity,

                Students = results
                    .Where(r =>
                        // الطالب ده قسمه الحالي هو القسم ده
                        r.DepartmentId == dept.Id ||
                        // أو الطالب ده كان اختار القسم ده كأول رغبة (بس اتنقل)
                        (r.DepartmentId != dept.Id && r.AcceptedPreferencePriority > 1)
                    )
                    .Select(r => new
                    {
                        StudentName = r.Student.FullName,
                        UniversityId = r.Student.UniversityId,
                        Gpa = r.GpaSnapshot,
                        PreferenceRank = r.AcceptedPreferencePriority,

                        // التعديل هنا: مطابقة الـ Decision للـ UI
                        Decision = r.IsUnallocated ? "Unallocated" :
                                   (r.DepartmentId == dept.Id && r.AcceptedPreferencePriority == 1) ? "Accepted" :
                                   "Moved to " + r.AcceptedPreferencePriority + " Preference",

                        IsAcceptedHere = r.DepartmentId == dept.Id,
                        IsUnallocated = r.IsUnallocated
                    })
                    .OrderByDescending(s => s.Gpa)
                    .ToList()
            }).ToList();

            var summary = new
            {
                RoundId = round.Id,
                TotalStudents = round.TotalStudents,
                TotalAccepted = results.Count(r => !r.IsUnallocated),
                TotalUnallocated = results.Count(r => r.IsUnallocated),
                CsSeatsFilled = results.Count(r => r.DepartmentId == 1),
                ItSeatsFilled = results.Count(r => r.DepartmentId == 2),
                IsSeatsFilled = results.Count(r => r.DepartmentId == 3)
            };

            return Ok(new
            {
                Summary = summary,
                Departments = previewData
            });
        }
    }
}