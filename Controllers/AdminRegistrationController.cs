using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System;
using System.Linq;
using System.Threading.Tasks;

namespace DeptPick.Controllers
{
    [ApiController]
    [Route("api/admin/registration")]
    [Authorize(Roles = "Admin")]
    public class AdminRegistrationController : ControllerBase
    {
        private readonly DBCONTEXTcs _context;

        public AdminRegistrationController(DBCONTEXTcs context)
        {
            _context = context;
        }

        // 1. قفل التسجيل الحالي
        [HttpPost("close")]
        public async Task<IActionResult> CloseRegistration()
        {
            var activePeriod = await _context.RegistrationPeriods
                .FirstOrDefaultAsync(r => r.IsActive == true);

            if (activePeriod == null)
                return NotFound(new { message = "No active registration period found." });

            if (activePeriod.IsClosed)
                return BadRequest(new { message = "Registration is already closed." });

            
            activePeriod.IsClosed = true;
            activePeriod.ClosesAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return Ok(new { message = "Registration closed successfully. Data is now locked." });
        }

        [HttpPost("reopen")]
        public async Task<IActionResult> ReopenRegistration([FromQuery] int additionalDays = 7)
        {
            var activePeriod = await _context.RegistrationPeriods
                .FirstOrDefaultAsync(r => r.IsActive == true);

            if (activePeriod == null)
                return NotFound(new { message = "No active registration period found." });

            if (!activePeriod.IsClosed)
                return BadRequest(new { message = "Registration is already open." });

           
            activePeriod.IsClosed = false;
            activePeriod.ClosesAt = DateTime.UtcNow.AddDays(additionalDays);

            await _context.SaveChangesAsync();

            return Ok(new { message = $"Registration reopened successfully. It will close again in {additionalDays} days." });
        }
        [HttpPost("new-batch")]
        public async Task<IActionResult> CreateNewBatch([FromQuery] int daysDuration = 14)
        {
            
            var oldPeriods = await _context.RegistrationPeriods
                .Where(r => r.IsActive == true)
                .ToListAsync();

            foreach (var old in oldPeriods)
            {
                old.IsActive = false;
                old.IsClosed = true;
            }

            // نعمل الفترة الجديدة
            var newBatch = new RegistrationPeriod
            {
                Name = $"Batch {await _context.RegistrationPeriods.CountAsync() + 1}",
                OpensAt = DateTime.UtcNow,
                ClosesAt = DateTime.UtcNow.AddDays(daysDuration),
                IsActive = true,
                IsClosed = false,
                CreatedAt = DateTime.UtcNow
            };

            _context.RegistrationPeriods.Add(newBatch);
            await _context.SaveChangesAsync();

            return Ok(new
            {
                message = $"New batch created successfully. It will close in {daysDuration} days.",
                batchId = newBatch.Id,
                batchName = newBatch.Name
            });
        }

        
        [HttpGet("status")]
        public async Task<IActionResult> GetRegistrationStatus()
        {
            var activePeriod = await _context.RegistrationPeriods
                .FirstOrDefaultAsync(r => r.IsActive == true);

            if (activePeriod == null)
                return Ok(new { isActive = false, message = "No registration period is currently active." });

            return Ok(new
            {
                isActive = activePeriod.IsActive,
                isClosed = activePeriod.IsClosed,
                batchName = activePeriod.Name,
                opensAt = activePeriod.OpensAt,
                closesAt = activePeriod.ClosesAt
            });
        }
    }
}