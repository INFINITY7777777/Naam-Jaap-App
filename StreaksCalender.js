import React, { useState, useMemo } from 'react';
import { View, Text, TouchableOpacity, StyleSheet, Dimensions } from 'react-native';

const StreaksCalendar = () => {
  // 1. STATE: Navigation (Current View)
  const [currentDate, setCurrentDate] = useState(new Date(2024, 11, 1)); // Started at Dec 2024 per your image

  // 2. STATE: Data (Dates the user completed the habit)
  // Format: YYYY-MM-DD. In a real app, fetch this from your DB/AsyncStorage.
  // I added the dates from your image (Dec 2, 3, 5, 20, 21, 22, 23, 24)
  const [completedDates, setCompletedDates] = useState([
    '2024-12-02', '2024-12-03', '2024-12-05',
    '2024-12-20', '2024-12-21', '2024-12-22', '2024-12-23', '2024-12-24',
  ]);

  // --- HELPER FUNCTIONS ---

  // Helper to format date as YYYY-MM-DD for comparison
  const formatDateKey = (date) => {
    return date.toISOString().split('T')[0];
  };

  // Logic to calculate the CURRENT streak
  const currentStreak = useMemo(() => {
    // Sort dates descending (newest first)
    const sorted = [...completedDates].sort((a, b) => new Date(b) - new Date(a));
    if (sorted.length === 0) return 0;

    const today = new Date();
    const todayStr = formatDateKey(today);
    const yesterday = new Date(today);
    yesterday.setDate(yesterday.getDate() - 1);
    const yesterdayStr = formatDateKey(yesterday);

    // If the user hasn't done it today OR yesterday, streak is broken (0)
    // Note: Adjust logic if you want to allow breaks
    if (sorted[0] !== todayStr && sorted[0] !== yesterdayStr) {
       // Check if the most recent date is "broken"
       // For demo purposes, we will just count the consecutive block of the latest entry
    }

    let streak = 0;
    let checkDate = new Date(sorted[0]); // Start checking from the most recent completion

    for (let i = 0; i < sorted.length; i++) {
      const entryDate = new Date(sorted[i]);
      
      // Compare dates (ignoring time)
      if (entryDate.toDateString() === checkDate.toDateString()) {
        streak++;
        // Move checkDate back one day for next iteration
        checkDate.setDate(checkDate.getDate() - 1);
      } else {
        break; // Sequence broken
      }
    }
    return streak;
  }, [completedDates]);

  // Navigation Handlers
  const changeMonth = (increment) => {
    const newDate = new Date(currentDate.getFullYear(), currentDate.getMonth() + increment, 1);
    setCurrentDate(newDate);
  };

  // --- CALENDAR GENERATION LOGIC ---

  const generateDays = () => {
    const year = currentDate.getFullYear();
    const month = currentDate.getMonth();

    const firstDayOfMonth = new Date(year, month, 1);
    const daysInMonth = new Date(year, month + 1, 0).getDate();

    // Calculate padding.
    // getDay() returns 0 for Sunday. We want Monday = 0, Sunday = 6.
    const startDayIndex = (firstDayOfMonth.getDay() + 6) % 7; 

    const daysArray = [];

    // 1. Add Empty Slots for days before the 1st
    for (let i = 0; i < startDayIndex; i++) {
      daysArray.push(null);
    }

    // 2. Add Actual Days
    for (let i = 1; i <= daysInMonth; i++) {
      daysArray.push(new Date(year, month, i));
    }

    return daysArray;
  };

  const days = generateDays();
  const monthLabel = currentDate.toLocaleString('default', { month: 'long', year: 'numeric' });

  return (
    <View style={styles.container}>
      
      {/* HEADER */}
      <View style={styles.header}>
        <Text style={styles.title}>{monthLabel}</Text>
        <View style={styles.navButtons}>
          <TouchableOpacity onPress={() => changeMonth(-1)} style={styles.arrowBtn}>
             <Text style={styles.arrowText}>‹</Text>
          </TouchableOpacity>
          <TouchableOpacity onPress={() => changeMonth(1)} style={styles.arrowBtn}>
            <Text style={styles.arrowText}>›</Text>
          </TouchableOpacity>
        </View>
      </View>

      {/* STREAK SUMMARY (New Feature) */}
      <View style={styles.streakContainer}>
        <Text style={styles.streakText}>🔥 Current Streak: {currentStreak} days</Text>
      </View>

      {/* WEEK DAYS HEADER (Mon - Sun) */}
      <View style={styles.weekDays}>
        {['M', 'T', 'W', 'T', 'F', 'S', 'S'].map((day, index) => (
          <Text key={index} style={styles.weekDayText}>{day}</Text>
        ))}
      </View>

      {/* DAYS GRID */}
      <View style={styles.calendarGrid}>
        {days.map((date, index) => {
          if (!date) {
            return <View key={`empty-${index}`} style={styles.dayCell} />;
          }

          const dateStr = formatDateKey(date);
          const isCompleted = completedDates.includes(dateStr);
          const dayNumber = date.getDate();

          return (
            <TouchableOpacity 
              key={dateStr} 
              style={[
                styles.dayCell, 
                isCompleted && styles.activeDayCell // Apply orange style if completed
              ]}
              onPress={() => {
                // Toggle completion logic
                if (isCompleted) {
                  setCompletedDates(prev => prev.filter(d => d !== dateStr));
                } else {
                  setCompletedDates(prev => [...prev, dateStr]);
                }
              }}
            >
              <Text style={[
                styles.dayText, 
                isCompleted && styles.activeDayText
              ]}>
                {dayNumber}
              </Text>
            </TouchableOpacity>
          );
        })}
      </View>
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    backgroundColor: '#fff',
    borderRadius: 24,
    padding: 20,
    width: '100%',
    maxWidth: 350, // Matches the compact card look
    shadowColor: '#000',
    shadowOpacity: 0.1,
    shadowRadius: 10,
    elevation: 5,
  },
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    marginBottom: 10,
  },
  title: {
    fontSize: 18,
    fontWeight: 'bold',
    color: '#5D4037', // Brownish text from image
  },
  navButtons: {
    flexDirection: 'row',
  },
  arrowBtn: {
    paddingHorizontal: 10,
  },
  arrowText: {
    fontSize: 24,
    color: '#FFAB91', // Light orange
    fontWeight: 'bold',
  },
  streakContainer: {
    marginBottom: 15,
    backgroundColor: '#FFF3E0', // Very light orange bg
    padding: 8,
    borderRadius: 8,
    alignItems: 'center'
  },
  streakText: {
    color: '#E64A19', // Darker orange
    fontWeight: '700',
    fontSize: 14,
  },
  weekDays: {
    flexDirection: 'row',
    justifyContent: 'space-around',
    marginBottom: 10,
  },
  weekDayText: {
    color: '#BCAAA4', // Muted text
    fontWeight: '600',
    width: 32,
    textAlign: 'center',
  },
  calendarGrid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    justifyContent: 'flex-start', // Use flex-start to align grid properly
  },
  dayCell: {
    width: '14.28%', // 100% divided by 7 columns
    aspectRatio: 1, // Keeps them circular/square
    justifyContent: 'center',
    alignItems: 'center',
    marginBottom: 5,
    borderRadius: 50,
  },
  dayText: {
    color: '#757575',
    fontSize: 14,
  },
  activeDayCell: {
    backgroundColor: '#FF5722', // The bright orange from your image
    shadowColor: '#FF5722',
    shadowOpacity: 0.4,
    shadowRadius: 4,
    elevation: 4,
  },
  activeDayText: {
    color: '#FFFFFF',
    fontWeight: 'bold',
  },
});

export default StreaksCalendar;