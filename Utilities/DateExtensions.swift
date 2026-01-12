import Foundation

/// Useful Date extensions for common operations and formatting

extension Date {
    
    // MARK: - Formatting
    
    /// Formats date as "MMM d, yyyy" (e.g., "Jan 12, 2026")
    var formattedShort: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: self)
    }
    
    /// Formats date as "MMMM d, yyyy at h:mm a" (e.g., "January 12, 2026 at 3:45 PM")
    var formattedLong: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy 'at' h:mm a"
        return formatter.string(from: self)
    }
    
    /// Formats date as "h:mm a" (e.g., "3:45 PM")
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.dateStyle = .none
        return formatter.string(from: self)
    }
    
    /// Formats date as ISO8601 string
    var iso8601String: String {
        let formatter = ISO8601DateFormatter()
        return formatter.string(from: self)
    }
    
    /// Custom format
    func formatted(_ format: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        return formatter.string(from: self)
    }
    
    // MARK: - Relative Time
    
    /// Returns relative time string (e.g., "2 hours ago", "Just now")
    var timeAgo: String {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents(
            [.year, .month, .weekOfYear, .day, .hour, .minute, .second],
            from: self,
            to: now
        )
        
        if let year = components.year, year > 0 {
            return year == 1 ? "1 year ago" : "\(year) years ago"
        }
        
        if let month = components.month, month > 0 {
            return month == 1 ? "1 month ago" : "\(month) months ago"
        }
        
        if let week = components.weekOfYear, week > 0 {
            return week == 1 ? "1 week ago" : "\(week) weeks ago"
        }
        
        if let day = components.day, day > 0 {
            return day == 1 ? "1 day ago" : "\(day) days ago"
        }
        
        if let hour = components.hour, hour > 0 {
            return hour == 1 ? "1 hour ago" : "\(hour) hours ago"
        }
        
        if let minute = components.minute, minute > 0 {
            return minute == 1 ? "1 minute ago" : "\(minute) minutes ago"
        }
        
        return "Just now"
    }
    
    // MARK: - Components
    
    /// Returns year component
    var year: Int {
        return Calendar.current.component(.year, from: self)
    }
    
    /// Returns month component (1-12)
    var month: Int {
        return Calendar.current.component(.month, from: self)
    }
    
    /// Returns day component
    var day: Int {
        return Calendar.current.component(.day, from: self)
    }
    
    /// Returns hour component (0-23)
    var hour: Int {
        return Calendar.current.component(.hour, from: self)
    }
    
    /// Returns minute component
    var minute: Int {
        return Calendar.current.component(.minute, from: self)
    }
    
    /// Returns weekday (1 = Sunday, 7 = Saturday)
    var weekday: Int {
        return Calendar.current.component(.weekday, from: self)
    }
    
    // MARK: - Calculations
    
    /// Adds specified number of days
    func adding(days: Int) -> Date {
        return Calendar.current.date(byAdding: .day, value: days, to: self) ?? self
    }
    
    /// Adds specified number of hours
    func adding(hours: Int) -> Date {
        return Calendar.current.date(byAdding: .hour, value: hours, to: self) ?? self
    }
    
    /// Adds specified number of minutes
    func adding(minutes: Int) -> Date {
        return Calendar.current.date(byAdding: .minute, value: minutes, to: self) ?? self
    }
    
    /// Returns start of day (00:00:00)
    var startOfDay: Date {
        return Calendar.current.startOfDay(for: self)
    }
    
    /// Returns end of day (23:59:59)
    var endOfDay: Date {
        var components = DateComponents()
        components.day = 1
        components.second = -1
        return Calendar.current.date(byAdding: components, to: startOfDay) ?? self
    }
    
    /// Returns start of week
    var startOfWeek: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: self)
        return calendar.date(from: components) ?? self
    }
    
    /// Returns start of month
    var startOfMonth: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: self)
        return calendar.date(from: components) ?? self
    }
    
    /// Returns end of month
    var endOfMonth: Date {
        let calendar = Calendar.current
        var components = DateComponents()
        components.month = 1
        components.second = -1
        return calendar.date(byAdding: components, to: startOfMonth) ?? self
    }
    
    // MARK: - Comparisons
    
    /// Checks if date is today
    var isToday: Bool {
        return Calendar.current.isDateInToday(self)
    }
    
    /// Checks if date is yesterday
    var isYesterday: Bool {
        return Calendar.current.isDateInYesterday(self)
    }
    
    /// Checks if date is tomorrow
    var isTomorrow: Bool {
        return Calendar.current.isDateInTomorrow(self)
    }
    
    /// Checks if date is in current week
    var isInCurrentWeek: Bool {
        return Calendar.current.isDate(self, equalTo: Date(), toGranularity: .weekOfYear)
    }
    
    /// Checks if date is in current month
    var isInCurrentMonth: Bool {
        return Calendar.current.isDate(self, equalTo: Date(), toGranularity: .month)
    }
    
    /// Checks if date is in current year
    var isInCurrentYear: Bool {
        return Calendar.current.isDate(self, equalTo: Date(), toGranularity: .year)
    }
    
    /// Checks if date is in the past
    var isInPast: Bool {
        return self < Date()
    }
    
    /// Checks if date is in the future
    var isInFuture: Bool {
        return self > Date()
    }
    
    /// Checks if date is weekend (Saturday or Sunday)
    var isWeekend: Bool {
        return Calendar.current.isDateInWeekend(self)
    }
    
    /// Checks if date is weekday (Monday-Friday)
    var isWeekday: Bool {
        return !isWeekend
    }
    
    /// Returns number of days between dates
    func daysBetween(_ date: Date) -> Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.day], from: self, to: date)
        return abs(components.day ?? 0)
    }
    
    /// Returns number of hours between dates
    func hoursBetween(_ date: Date) -> Int {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour], from: self, to: date)
        return abs(components.hour ?? 0)
    }
}

// MARK: - Usage Examples

/*
 
 let now = Date()
 
 // Formatting
 print(now.formattedShort) // "Jan 12, 2026"
 print(now.formattedLong)  // "January 12, 2026 at 3:45 PM"
 print(now.formattedTime)  // "3:45 PM"
 print(now.formatted("yyyy-MM-dd")) // "2026-01-12"
 
 // Relative time
 let yesterday = now.adding(days: -1)
 print(yesterday.timeAgo) // "1 day ago"
 
 let twoHoursAgo = now.adding(hours: -2)
 print(twoHoursAgo.timeAgo) // "2 hours ago"
 
 // Components
 print(now.year)    // 2026
 print(now.month)   // 1
 print(now.day)     // 12
 
 // Calculations
 let tomorrow = now.adding(days: 1)
 let nextWeek = now.adding(days: 7)
 
 print(now.startOfDay)   // 2026-01-12 00:00:00
 print(now.endOfDay)     // 2026-01-12 23:59:59
 print(now.startOfWeek)  // Start of current week
 print(now.startOfMonth) // 2026-01-01 00:00:00
 
 // Comparisons
 print(now.isToday)         // true
 print(now.isWeekend)       // depends on day
 print(now.isInCurrentWeek) // true
 print(tomorrow.isInFuture) // true
 
 // Days between
 let futureDate = now.adding(days: 30)
 print(now.daysBetween(futureDate)) // 30
 
 */
