import React, { createContext, useContext, useState, useEffect } from 'react';

export type RecurrenceType = 'once' | 'daily' | 'weekday' | 'specific_date' | 'monthly';

export interface Reminder {
  id: string;
  time: string; // "HH:mm" format
  date?: string; // "YYYY-MM-DD" used if recurrence === 'specific_date'
  text: string;
  recurrence: RecurrenceType;
  lastTriggeredDate?: string; // "YYYY-MM-DD"
  enabled: boolean;
}

export interface SedentarySettings {
  sleepEnabled: boolean;
  sleepMinutes: number;
  stretchEnabled: boolean;
  stretchMinutes: number;
}

export interface SnoozedReminder {
  reminderId: string;
  snoozeUntilMs: number;
}

interface AppContextType {
  isSettingsOpen: boolean;
  setIsSettingsOpen: (v: boolean) => void;
  catName: string;
  setCatName: (v: string) => void;
  catSkin: string;
  setCatSkin: (v: string) => void;
  reminders: Reminder[];
  addReminder: (r: Omit<Reminder, 'id'>) => void;
  updateReminder: (id: string, updates: Partial<Reminder>) => void;
  removeReminder: (id: string) => void;
  markReminderTriggered: (id: string, date: string) => void;
  snoozedReminders: SnoozedReminder[];
  snoozeReminder: (id: string, msFromNow: number) => void;
  clearSnooze: (id: string) => void;
  sedentarySettings: SedentarySettings;
  setSedentarySettings: (s: SedentarySettings) => void;
}

const AppContext = createContext<AppContextType | null>(null);

export function AppProvider({ children }: { children: React.ReactNode }) {
  const [isSettingsOpen, setIsSettingsOpen] = useState(false);

  const [catName, setCatName] = useState<string>(() => {
    return localStorage.getItem('cat-name') || '咪咪';
  });

  const [catSkin, setCatSkin] = useState<string>(() => {
    return localStorage.getItem('cat-skin') || 'black';
  });

  const [reminders, setReminders] = useState<Reminder[]>(() => {
    try {
      const saved = localStorage.getItem('cat-reminders');
      return saved ? JSON.parse(saved) : [];
    } catch {
      return [];
    }
  });

  const [snoozedReminders, setSnoozedReminders] = useState<SnoozedReminder[]>([]);

  const [sedentarySettings, setSedentarySettings] = useState<SedentarySettings>(() => {
    try {
      const saved = localStorage.getItem('cat-sedentary');
      const parsed = saved ? JSON.parse(saved) : null;
      if (parsed) {
         // handle migration from old format
         if ('enabled' in parsed) {
            return {
               sleepEnabled: parsed.enabled,
               sleepMinutes: parsed.sleepMinutes || 5,
               stretchEnabled: parsed.enabled,
               stretchMinutes: parsed.stretchMinutes || 10
            };
         }
         return parsed;
      }
      return { sleepEnabled: true, sleepMinutes: 5, stretchEnabled: true, stretchMinutes: 10 };
    } catch {
      return { sleepEnabled: true, sleepMinutes: 5, stretchEnabled: true, stretchMinutes: 10 };
    }
  });

  useEffect(() => { localStorage.setItem('cat-name', catName); }, [catName]);
  useEffect(() => { localStorage.setItem('cat-skin', catSkin); }, [catSkin]);
  useEffect(() => { localStorage.setItem('cat-reminders', JSON.stringify(reminders)); }, [reminders]);
  useEffect(() => { localStorage.setItem('cat-sedentary', JSON.stringify(sedentarySettings)); }, [sedentarySettings]);

  const addReminder = (reminder: Omit<Reminder, 'id'>) => {
    setReminders(prev => [...prev, { ...reminder, id: crypto.randomUUID() }]);
  };
  const updateReminder = (id: string, updates: Partial<Reminder>) => {
    setReminders(prev => prev.map(r => {
      if (r.id === id) {
        const updated = { ...r, ...updates };
        delete updated.lastTriggeredDate;
        return updated;
      }
      return r;
    }));
  };
  const removeReminder = (id: string) => {
    setReminders(prev => prev.filter(r => r.id !== id));
  };
  const markReminderTriggered = (id: string, date: string) => {
    setReminders(prev => prev.map(r => r.id === id ? { ...r, lastTriggeredDate: date } : r));
  };
  const snoozeReminder = (id: string, msFromNow: number) => {
    setSnoozedReminders(prev => [...prev.filter(sr => sr.reminderId !== id), { reminderId: id, snoozeUntilMs: Date.now() + msFromNow }]);
  };
  const clearSnooze = (id: string) => {
    setSnoozedReminders(prev => prev.filter(sr => sr.reminderId !== id));
  };

  return (
    <AppContext.Provider value={{
      isSettingsOpen, setIsSettingsOpen,
      catName, setCatName,
      catSkin, setCatSkin,
      reminders, addReminder, updateReminder, removeReminder, markReminderTriggered,
      snoozedReminders, snoozeReminder, clearSnooze,
      sedentarySettings, setSedentarySettings
    }}>
      {children}
    </AppContext.Provider>
  );
}

export function useAppStore() {
  const ctx = useContext(AppContext);
  if (!ctx) throw new Error("useAppStore must be used within AppProvider");
  return ctx;
}
