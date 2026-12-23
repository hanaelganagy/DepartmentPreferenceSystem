using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace DeptPick.Services
{
    public class AllocationService
    {
        private readonly DBCONTEXTcs _context;

        public AllocationService(DBCONTEXTcs context)
        {
            _context = context;
        }

        private sealed class Candidate
        {
            public int StudentId { get; set; }
            public string StudentName { get; set; } = "";
            public string UniversityId { get; set; } = "";
            public double Gpa { get; set; }
            public List<PreferenceItem> Preferences { get; set; } = new();
        }

        private sealed class PreferenceItem
        {
            public int DepartmentId { get; set; }
            public int Priority { get; set; }
        }

        private sealed class AllocationOutcome
        {
            public Dictionary<int, int> Assignments { get; set; } = new();
            public Dictionary<int, List<int>> ProposalHistory { get; set; } = new();
        }

        private sealed class DepartmentInfo
        {
            public int Id { get; set; }
            public string Name { get; set; } = "";
            public string Code { get; set; } = "";
            public int Capacity { get; set; }
        }

        // departments لازم تكون بالترتيب: CS ثم IT ثم IS
        private static AllocationOutcome RunMatching(
            List<Candidate> candidates,
            List<DepartmentInfo> departments)
        {
            var outcome = new AllocationOutcome();
            var seats = departments.ToDictionary(d => d.Id, d => d.Capacity);
            var nextIndex = candidates.ToDictionary(c => c.StudentId, c => 0);
            var processed = new HashSet<int>();

            // رغبات الأقسام التلاتة فقط
            var choices = candidates.ToDictionary(
                c => c.StudentId,
                c => c.Preferences
                    .Where(p => seats.ContainsKey(p.DepartmentId))
                    .Select(p => p.DepartmentId)
                    .ToList());

            foreach (var c in candidates)
                outcome.ProposalHistory[c.StudentId] = new List<int>();

            var ranked = candidates
                .OrderByDescending(c => c.Gpa)
                .ThenBy(c => c.StudentId)
                .ToList();

            foreach (var department in departments)
            {
                processed.Add(department.Id);

                var applicants = ranked
                    .Where(c =>
                        !outcome.Assignments.ContainsKey(c.StudentId) &&
                        nextIndex[c.StudentId] < choices[c.StudentId].Count &&
                        choices[c.StudentId][nextIndex[c.StudentId]] == department.Id)
                    .ToList();

                foreach (var c in applicants)
                {
                    var list = choices[c.StudentId];

                    while (nextIndex[c.StudentId] < list.Count)
                    {
                        int deptId = list[nextIndex[c.StudentId]];

                        // قسم لسه دوره مجاش: الطالب يستنى جدوله
                        if (!processed.Contains(deptId))
                            break;

                        nextIndex[c.StudentId]++;

                        // قسم سابق سعته خلصت: نعديه للرغبة اللي بعدها
                        if (deptId != department.Id && seats[deptId] <= 0)
                            continue;

                        outcome.ProposalHistory[c.StudentId].Add(deptId);

                        if (seats[deptId] > 0)
                        {
                            seats[deptId]--;
                            outcome.Assignments[c.StudentId] = deptId;
                            break;
                        }
                    }
                }
            }

            return outcome;
        }

        public async Task<string> RunAllocationAsync(int adminId)
        {
            var activePeriod = await _context.RegistrationPeriods
                .FirstOrDefaultAsync(r =>
                    r.IsActive == true &&
                    r.IsClosed == true);

            if (activePeriod == null)
                return "Registration must be closed before running allocation.";

            bool existingRound = await _context.AllocationRounds
                .AnyAsync(r => r.RegistrationPeriodId == activePeriod.Id);

            if (existingRound)
                return "An allocation round already exists for this registration period.";

            var submissions = await _context.PreferenceSubmissions
                .Include(p => p.Student)
                .Include(p => p.StudentPreferences)
                .Where(p =>
                    p.RegistrationPeriodId == activePeriod.Id &&
                    p.Status == 1)
                .ToListAsync();

            if (!submissions.Any())
                return "No confirmed applications found to allocate.";

            // منع وجود أكثر من تقديم لنفس الطالب
            var duplicateStudents = submissions
                .GroupBy(s => s.StudentId)
                .Where(g => g.Count() > 1)
                .Select(g => g.Key)
                .ToList();

            if (duplicateStudents.Any())
                return "Duplicate confirmed submissions found for one or more students.";

            var candidates = submissions.Select(s => new Candidate
            {
                StudentId = s.StudentId,
                StudentName = s.Student.FullName,
                UniversityId = s.Student.UniversityId,
                Gpa = Convert.ToDouble(s.Student.CumulativeGpa),

                Preferences = s.StudentPreferences
                    .OrderBy(p => p.Priority)
                    .Select(p => new PreferenceItem
                    {
                        DepartmentId = p.DepartmentId,
                        Priority = p.Priority
                    })
                    .ToList()
            }).ToList();

            if (candidates.Any(c => c.Preferences.Count == 0))
                return "One or more students have no submitted preferences.";

            if (candidates.Any(c =>
                c.Preferences.Select(p => p.Priority).Distinct().Count()
                != c.Preferences.Count))
            {
                return "Duplicate preference priorities were found.";
            }

            if (candidates.Any(c =>
                c.Preferences.Select(p => p.DepartmentId).Distinct().Count()
                != c.Preferences.Count))
            {
                return "A student cannot select the same department more than once.";
            }

            var departments = await _context.Departments
                .Where(d => d.CollegeId == 1)
                .ToListAsync();

            // IDs المستخدمة في المشروع:
            // 1 = CS, 2 = IT, 3 = IS
            var cs = departments.FirstOrDefault(d => d.Id == 1);
            var it = departments.FirstOrDefault(d => d.Id == 2);
            var infoSys = departments.FirstOrDefault(d => d.Id == 3);

            if (cs == null || it == null || infoSys == null)
                return "CS, IT and IS departments must exist.";

            int totalStudents = candidates.Count;

            int csCapacity = (int)Math.Floor(totalStudents * 0.40);
            int itCapacity = (int)Math.Floor(totalStudents * 0.30);
            int isCapacity = totalStudents - csCapacity - itCapacity;

            var departmentInfos = new List<DepartmentInfo>
            {
                new DepartmentInfo
                {
                    Id = cs.Id,
                    Name = cs.Name,
                    Code = cs.Code,
                    Capacity = csCapacity
                },
                new DepartmentInfo
                {
                    Id = it.Id,
                    Name = it.Name,
                    Code = it.Code,
                    Capacity = itCapacity
                },
                new DepartmentInfo
                {
                    Id = infoSys.Id,
                    Name = infoSys.Name,
                    Code = infoSys.Code,
                    Capacity = isCapacity
                }
            };

            var outcome = RunMatching(candidates, departmentInfos);

            using var transaction =
                await _context.Database.BeginTransactionAsync();

            try
            {
                int roundNumber =
                    await _context.AllocationRounds.CountAsync() + 1;

                var round = new AllocationRound
                {
                    RegistrationPeriodId = activePeriod.Id,
                    RoundNumber = roundNumber,
                    TotalStudents = totalStudents,
                    CsCapacity = csCapacity,
                    ItCapacity = itCapacity,
                    IsCapacity = isCapacity,
                    Status = 0,
                    CreatedAt = DateTime.UtcNow,
                    CreatedByAdminId = adminId
                };

                _context.AllocationRounds.Add(round);

                await _context.SaveChangesAsync();

                var allocationResults = new List<AllocationResult>();

                foreach (var candidate in candidates)
                {
                    bool isAllocated =
                        outcome.Assignments.TryGetValue(
                            candidate.StudentId,
                            out int assignedDepartmentId);

                    int? acceptedPriority = null;

                    if (isAllocated)
                    {
                        acceptedPriority = candidate.Preferences
                            .Where(p =>
                                p.DepartmentId == assignedDepartmentId)
                            .Select(p => (int?)p.Priority)
                            .FirstOrDefault();
                    }

                    allocationResults.Add(new AllocationResult
                    {
                        AllocationRoundId = round.Id,
                        StudentId = candidate.StudentId,
                        DepartmentId = isAllocated
                            ? assignedDepartmentId
                            : null,
                        GpaSnapshot = (decimal)candidate.Gpa,
                        AcceptedPreferencePriority = acceptedPriority,
                        IsUnallocated = !isAllocated
                    });
                }

                await _context.AllocationResults.AddRangeAsync(
                    allocationResults);

                await _context.SaveChangesAsync();

                await transaction.CommitAsync();

                return $"Allocation completed successfully. Total students: {totalStudents}, allocated: {outcome.Assignments.Count}, unallocated: {totalStudents - outcome.Assignments.Count}.";
            }
            catch
            {
                await transaction.RollbackAsync();
                throw;
            }
        }

        // Preview: يعيد بناء مسار كل طالب بنفس خوارزمية التوزيع
        public async Task<object?> GetAllocationPreviewAsync()
        {
            var round = await _context.AllocationRounds
                .OrderByDescending(r => r.Id)
                .FirstOrDefaultAsync();

            if (round == null)
                return null;

            var results = await _context.AllocationResults
                .Include(r => r.Student)
                .Include(r => r.Department)
                .Where(r => r.AllocationRoundId == round.Id)
                .ToListAsync();

            var studentIds = results
                .Select(r => r.StudentId)
                .Distinct()
                .ToList();

            var preferences = await _context.StudentPreferences
                .Include(p => p.Submission)
                .Where(p =>
                    studentIds.Contains(p.Submission.StudentId) &&
                    p.Submission.RegistrationPeriodId ==
                    round.RegistrationPeriodId &&
                    p.Submission.Status == 1)
                .ToListAsync();

            var preferencesByStudent = preferences
                .GroupBy(p => p.Submission.StudentId)
                .ToDictionary(
                    g => g.Key,
                    g => g.OrderBy(p => p.Priority)
                        .Select(p => new PreferenceItem
                        {
                            DepartmentId = p.DepartmentId,
                            Priority = p.Priority
                        })
                        .ToList());

            var candidates = results.Select(r => new Candidate
            {
                StudentId = r.StudentId,
                StudentName = r.Student.FullName,
                UniversityId = r.Student.UniversityId,
                Gpa = Convert.ToDouble(r.GpaSnapshot),
                Preferences = preferencesByStudent.ContainsKey(r.StudentId)
                    ? preferencesByStudent[r.StudentId]
                    : new List<PreferenceItem>()
            }).ToList();

            var departments = await _context.Departments
                .Where(d => d.CollegeId == 1)
                .ToListAsync();

            var departmentInfos = new List<DepartmentInfo>
            {
                new DepartmentInfo
                {
                    Id = 1,
                    Name = departments.First(d => d.Id == 1).Name,
                    Code = departments.First(d => d.Id == 1).Code,
                    Capacity = round.CsCapacity
                },
                new DepartmentInfo
                {
                    Id = 2,
                    Name = departments.First(d => d.Id == 2).Name,
                    Code = departments.First(d => d.Id == 2).Code,
                    Capacity = round.ItCapacity
                },
                new DepartmentInfo
                {
                    Id = 3,
                    Name = departments.First(d => d.Id == 3).Name,
                    Code = departments.First(d => d.Id == 3).Code,
                    Capacity = round.IsCapacity
                }
            };

            var outcome = RunMatching(candidates, departmentInfos);

            var previewDepartments = departmentInfos.Select(dept =>
            {
                var students = candidates
                    .Where(c =>
                        outcome.ProposalHistory[c.StudentId]
                            .Contains(dept.Id))
                    .Select(c =>
                    {
                        var history = outcome.ProposalHistory[c.StudentId];
                        int currentIndex = history.IndexOf(dept.Id);

                        bool acceptedHere =
                            outcome.Assignments.TryGetValue(
                                c.StudentId,
                                out int assignedDept) &&
                            assignedDept == dept.Id;

                        string decision;

                        if (acceptedHere)
                        {
                            decision = "Accepted";
                        }
                        else if (currentIndex + 1 < history.Count)
                        {
                            int nextDepartmentId = history[currentIndex + 1];

                            var nextDepartment = departmentInfos
                                .First(d => d.Id == nextDepartmentId);

                            decision = $"Moved to {nextDepartment.Code}";
                        }
                        else
                        {
                            decision = "Unallocated";
                        }

                        int preferenceRank = c.Preferences
                            .Where(p => p.DepartmentId == dept.Id)
                            .Select(p => p.Priority)
                            .FirstOrDefault();

                        return new
                        {
                            StudentId = c.StudentId,
                            StudentName = c.StudentName,
                            UniversityId = c.UniversityId,
                            Gpa = c.Gpa,
                            PreferenceRank = preferenceRank,
                            Decision = decision,
                            IsAcceptedHere = acceptedHere,
                            IsUnallocated = !outcome.Assignments
                                .ContainsKey(c.StudentId)
                        };
                    })
                    .OrderByDescending(s => s.Gpa)
                    .ThenBy(s => s.StudentId)
                    .ToList();

                return new
                {
                    DepartmentId = dept.Id,
                    DepartmentName = dept.Name,
                    Code = dept.Code,
                    Capacity = dept.Capacity,
                    SeatsFilled = students.Count(s => s.IsAcceptedHere),
                    Students = students
                };
            }).ToList();

            int totalAccepted = outcome.Assignments.Count;
            int totalUnallocated = candidates.Count - totalAccepted;

            return new
            {
                Status = round.Status,
                Summary = new
                {
                    RoundId = round.Id,
                    RoundNumber = round.RoundNumber,
                    TotalStudents = round.TotalStudents,
                    TotalAccepted = totalAccepted,
                    TotalUnallocated = totalUnallocated,
                    CsSeatsFilled = outcome.Assignments.Count(a => a.Value == 1),
                    ItSeatsFilled = outcome.Assignments.Count(a => a.Value == 2),
                    IsSeatsFilled = outcome.Assignments.Count(a => a.Value == 3),
                    CsCapacity = round.CsCapacity,
                    ItCapacity = round.ItCapacity,
                    IsCapacity = round.IsCapacity
                },
                Departments = previewDepartments
            };
        }
    }
}