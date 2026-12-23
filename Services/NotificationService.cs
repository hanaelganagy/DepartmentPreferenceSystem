using DeptPick;
using System;
using System.Threading.Tasks;

namespace DeptPick.Services
{
    public class NotificationService
    {
        private readonly DBCONTEXTcs _context;

        public NotificationService(DBCONTEXTcs context)
        {
            _context = context;
        }

        public async Task SendNotificationAsync(int studentId, string title, string body, int type = 3)
        {
            var notification = new Notification
            {
                StudentId = studentId,
                Title = title,
                Body = body,
                Type = type,
                IsRead = false,
                CreatedAt = DateTime.UtcNow,
                SentAt = DateTime.UtcNow
            };

            _context.Notifications.Add(notification);
            await _context.SaveChangesAsync();
        }
    }
}