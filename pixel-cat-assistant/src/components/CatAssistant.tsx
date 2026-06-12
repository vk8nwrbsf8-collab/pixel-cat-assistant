import React, { useState, useEffect, useRef } from 'react';
import { PixelCat, CatState } from './PixelCat';
import { useAppStore, Reminder } from '../store';

function getLocalTimeHHMM() {
  const d = new Date();
  return `${d.getHours().toString().padStart(2, '0')}:${d.getMinutes().toString().padStart(2, '0')}`;
}
function getLocalDateString() {
  const d = new Date();
  return `${d.getFullYear()}-${(d.getMonth() + 1).toString().padStart(2, '0')}-${d.getDate().toString().padStart(2, '0')}`;
}
function isWeekday() {
  const day = new Date().getDay();
  return day >= 1 && day <= 5;
}

type Mode = 'PATROL' | 'SLEEPING' | 'SEDENTARY_WARN' | 'SEDENTARY_MELT' | 'REMINDING' | 'WAKING_UP' | 'ACKNOWLEDGE' | 'GOODBYE' | 'EXITING' | 'ACKNOWLEDGE_EXIT';

interface CatAssistantProps {
  isDockVisible: boolean;
  onExit: () => void;
}

export function CatAssistant({ isDockVisible, onExit }: CatAssistantProps) {
  const { catName, catSkin, reminders, markReminderTriggered, snoozedReminders, clearSnooze, snoozeReminder, sedentarySettings, isSettingsOpen, setIsSettingsOpen } = useAppStore();

  const [posX, setPosX] = useState(0);
  const [facing, setFacing] = useState<'left' | 'right'>('right');
  const [mode, setMode] = useState<Mode>('PATROL');
  const [isHovered, setIsHovered] = useState(false);
  
  const [speech, setSpeech] = useState<{ text: string; expiresAt?: number; top?: boolean } | null>(null);
  const [activeReminder, setActiveReminder] = useState<Reminder | null>(null);
  const [showZzz, setShowZzz] = useState(false);
  const [catState, setCatState] = useState<CatState>('idle');

  // Refs
  const posRef = useRef(posX);
  const facingRef = useRef(facing);
  const modeRef = useRef(mode);
  const hoverRef = useRef(isHovered);
  const speechRef = useRef(speech);
  const setOpenRef = useRef(isSettingsOpen);
  
  useEffect(() => { posRef.current = posX; }, [posX]);
  useEffect(() => { facingRef.current = facing; }, [facing]);
  useEffect(() => { modeRef.current = mode; }, [mode]);
  useEffect(() => { hoverRef.current = isHovered; }, [isHovered]);
  useEffect(() => { speechRef.current = speech; }, [speech]);
  useEffect(() => { setOpenRef.current = isSettingsOpen; }, [isSettingsOpen]);

  // Timers
  const lastCatInteractRef = useRef(Date.now());
  const continuousUseStartRef = useRef(Date.now());
  const globalActRef = useRef(Date.now());
  const stateStartRef = useRef(Date.now());
  const hoverStartRef = useRef(0);
  const lastMeowRef = useRef(0);

  const setModeAndStart = (m: Mode) => {
    setMode(m);
    stateStartRef.current = Date.now();
  };

  const interactWithCat = () => {
    const now = Date.now();
    lastCatInteractRef.current = now;
    continuousUseStartRef.current = now;
  };

  // Global activity tracking
  useEffect(() => {
    const act = () => {
      const now = Date.now();
      if (now - globalActRef.current > 5 * 60 * 1000) {
         continuousUseStartRef.current = now;
      }
      globalActRef.current = now;
    };
    window.addEventListener('mousemove', act);
    window.addEventListener('keydown', act);
    return () => {
      window.removeEventListener('mousemove', act);
      window.removeEventListener('keydown', act);
    };
  }, []);

  // TICKER: 100ms
  useEffect(() => {
    let tickCount = 0;
    const interval = setInterval(() => {
      const now = Date.now();
      tickCount++;

      const isSettingsOpenNow = setOpenRef.current;
      const currentMode = modeRef.current;
      const isHov = hoverRef.current;
      const timeInState = now - stateStartRef.current;

      // Clear expired speech
      if (speechRef.current && speechRef.current.expiresAt && now >= speechRef.current.expiresAt) {
        setSpeech(null);
      }

      // Timeouts
      if (currentMode === 'ACKNOWLEDGE') {
         if (timeInState >= 1000) {
            setModeAndStart('PATROL');
         }
      } else if (currentMode === 'WAKING_UP') {
         if (timeInState >= 2000) {
            setModeAndStart('PATROL');
         }
      } else if (currentMode === 'ACKNOWLEDGE_EXIT') {
         if (timeInState >= 2000) {
            setModeAndStart('PATROL');
         }
      } else if (currentMode === 'GOODBYE') {
         if (timeInState >= 3 * 60 * 1000) {
            setModeAndStart('PATROL');
            setSpeech(null);
         }
      } else if (currentMode === 'SEDENTARY_WARN') {
         if (timeInState >= 60 * 1000) { // 1 min no click
            setModeAndStart('SEDENTARY_MELT');
            setSpeech({ text: "哼哼！", expiresAt: now + 5000, top: false });
         }
      } else if (currentMode === 'SEDENTARY_MELT') {
         if (timeInState >= 5 * 60 * 1000) { // 5 mins ignore
            setModeAndStart('SLEEPING');
            setSpeech(null);
         }
      } else if (currentMode === 'REMINDING') {
         if (timeInState >= 5 * 60 * 1000) {
            setModeAndStart('PATROL');
            setActiveReminder(null);
            setSpeech(null);
         }
      } else if (currentMode === 'SLEEPING') {
         if (timeInState >= 10 * 60 * 1000) {
            // Wake auto after 10m
            setModeAndStart('WAKING_UP');
            setSpeech({ text: "Wuwa！", expiresAt: now + 1000, top: false });
         }
      }

      // Triggers (only if settings closed and not currently blocked)
      if (!isSettingsOpenNow && (currentMode === 'PATROL' || currentMode === 'SLEEPING')) {
         const timeSinceKbdInteract = now - continuousUseStartRef.current;
         const timeSinceCatInteract = now - lastCatInteractRef.current;

         // Sedentary (priority over sleep)
         if (sedentarySettings.stretchEnabled && timeSinceKbdInteract >= sedentarySettings.stretchMinutes * 60 * 1000) {
             setModeAndStart('SEDENTARY_WARN');
             setSpeech({ text: "起来玩！", expiresAt: now + 60000, top: true });
         } 
         // Sleep
         else if (sedentarySettings.sleepEnabled && currentMode === 'PATROL' && timeSinceCatInteract >= sedentarySettings.sleepMinutes * 60 * 1000) {
             setModeAndStart('SLEEPING');
             setSpeech(null);
         }
      }

      // Check Reminders (priority highest)
      if (currentMode !== 'REMINDING' && currentMode !== 'ACKNOWLEDGE' && currentMode !== 'WAKING_UP') {
        const nowTime = getLocalTimeHHMM();
        const nowDate = getLocalDateString();
        let triggeredTask: Reminder | null = null;
        
        // Use reverse to check newest reminders first
        const sortedReminders = [...reminders.filter(r => r.enabled !== false)].reverse();
        
        for (const r of sortedReminders) {
          if (r.time === nowTime && !triggeredTask) {
             let hit = false;
             if (r.recurrence === 'once' && r.lastTriggeredDate !== nowDate) hit = true;
             else if (r.recurrence === 'daily' && r.lastTriggeredDate !== nowDate) hit = true;
             else if (r.recurrence === 'weekday' && isWeekday() && r.lastTriggeredDate !== nowDate) hit = true;
             else if (r.recurrence === 'specific_date' && r.date === nowDate && r.lastTriggeredDate !== nowDate) hit = true;
             else if (r.recurrence === 'monthly' && r.date && Number(nowDate.split('-')[2]) === Number(r.date.split('-')[2]) && r.lastTriggeredDate !== nowDate) hit = true;
             
             if (hit) {
               triggeredTask = r;
               markReminderTriggered(r.id, nowDate);
             }
          } else if (r.time === nowTime && triggeredTask) {
             // Just mark other matching as triggered so they don't fire later today
             let hit = false;
             if (r.recurrence === 'once' && r.lastTriggeredDate !== nowDate) hit = true;
             else if (r.recurrence === 'daily' && r.lastTriggeredDate !== nowDate) hit = true;
             else if (r.recurrence === 'weekday' && isWeekday() && r.lastTriggeredDate !== nowDate) hit = true;
             else if (r.recurrence === 'specific_date' && r.date === nowDate && r.lastTriggeredDate !== nowDate) hit = true;
             else if (r.recurrence === 'monthly' && r.date && Number(nowDate.split('-')[2]) === Number(r.date.split('-')[2]) && r.lastTriggeredDate !== nowDate) hit = true;
             if (hit) markReminderTriggered(r.id, nowDate);
          }
        }

        snoozedReminders.forEach(sr => {
           if (now >= sr.snoozeUntilMs) {
              const r = reminders.find(x => x.id === sr.reminderId);
              if (r && r.enabled !== false) triggeredTask = r;
              clearSnooze(sr.reminderId);
           }
        });

        if (triggeredTask) {
           setModeAndStart('REMINDING');
           setActiveReminder(triggeredTask);
           setSpeech({ text: `「${(triggeredTask as Reminder).text}」！`, expiresAt: now + 5 * 60 * 1000, top: true });
        }
      }

      // Visuals Update (Render State)
      if (isSettingsOpenNow) {
         if (currentMode === 'SLEEPING') {
            setShowZzz(Math.floor(now / 3000) % 2 === 0);
            if (isHov && now - hoverStartRef.current > 200) {
               setCatState(now % 5000 < 500 ? 'melt_sleep_tail' : 'melt_sleep');
            } else {
               setCatState('melt_sleep');
            }
         } else {
            setShowZzz(false);
            setCatState(now % 3000 < 200 ? 'idle_blink' : 'idle');
         }
         return; // Settings blocks walking
      }

      // Compute visual for non-settings
      if (currentMode === 'SLEEPING') {
         setShowZzz(Math.floor(now / 3000) % 2 === 0);
         if (isHov && now - hoverStartRef.current > 200) {
            setCatState(now % 5000 < 500 ? 'melt_sleep_tail' : 'melt_sleep');
         } else {
            setCatState('melt_sleep');
         }
      } else {
         setShowZzz(false);
         if (currentMode === 'PATROL') {
            if (isHov) {
               setCatState('idle');
            } else {
               // Update dock boundaries
               const catWidth = 80;
               const dockMax = 188.5; // (457 / 2) - (80 / 2)
               const screenMax = window.innerWidth / 2 - catWidth / 2;
               const maxPos = isDockVisible ? dockMax : screenMax;
               const minPos = -maxPos;
               const moveDist = isDockVisible ? 3 : 5; // speed in px per tick
               let newPos = posRef.current + (facingRef.current === 'right' ? moveDist : -moveDist);
               if (newPos > maxPos) { newPos = maxPos; setFacing('left'); }
               if (newPos < minPos) { newPos = minPos; setFacing('right'); }
               setPosX(newPos);
               setCatState((Math.floor(tickCount / 4) % 2 === 0) ? 'walk1' : 'walk2');
            }
         } else if (currentMode === 'SEDENTARY_WARN' || currentMode === 'REMINDING') {
            setCatState('idle');
         } else if (currentMode === 'SEDENTARY_MELT') {
            setCatState('melt_eyes');
         } else if (currentMode === 'ACKNOWLEDGE') {
            setCatState('idle');
         } else if (currentMode === 'WAKING_UP') {
            setCatState('idle');
         } else if (currentMode === 'ACKNOWLEDGE_EXIT') {
            setCatState('idle');
         } else if (currentMode === 'GOODBYE') {
            setCatState('idle');
         } else if (currentMode === 'EXITING') {
            setCatState('idle');
         }
      }

    }, 100);
    return () => clearInterval(interval);
  }, [isDockVisible, reminders, snoozedReminders, sedentarySettings]);

  // Hover Events
  const handleMouseEnter = () => {
    setIsHovered(true);
    hoverStartRef.current = Date.now();
    interactWithCat();
    const currentMode = modeRef.current;
    
    // Bubble Meow!
    if (setOpenRef.current) {
        // No bubble if hover in settings, except if click which is handled in click
    } else {
        if (currentMode === 'PATROL') {
           setSpeech({ text: "Meow！", expiresAt: Date.now() + 1500, top: false });
           lastMeowRef.current = Date.now();
           
           // Loop every 10s if hover maintained
           const hoverLoop = setInterval(() => {
              if (!hoverRef.current) { clearInterval(hoverLoop); return; }
              setSpeech({ text: "Meow！", expiresAt: Date.now() + 1500, top: false });
           }, 10000);
        }
    }
  };

  const handleMouseLeave = () => {
    setIsHovered(false);
    interactWithCat();
    if (modeRef.current === 'PATROL') {
       if (speechRef.current && speechRef.current.text === "Meow！") {
          setSpeech(null); // clear hover bubble
       }
    }
  };

  // Click Events
  const pendingClickRef = useRef<NodeJS.Timeout | null>(null);

  const handleClickWrapper = () => {
    interactWithCat();
    if (pendingClickRef.current) {
       clearTimeout(pendingClickRef.current);
       pendingClickRef.current = null;
       handleDoubleClick();
    } else {
       pendingClickRef.current = setTimeout(() => {
          pendingClickRef.current = null;
          handleSingleClick();
       }, 250);
    }
  };

  const handleDoubleClick = () => {
    const currentMode = modeRef.current;
    if (currentMode === 'SLEEPING') {
       setIsSettingsOpen(true);
    } else {
       // if not sleeping, double click acts like single click + single click?
       handleSingleClick();
    }
  };

  const handleSingleClick = () => {
    const currentMode = modeRef.current;
    if (currentMode === 'GOODBYE' || currentMode === 'EXITING' || currentMode === 'ACKNOWLEDGE_EXIT') return;

    const now = Date.now();

    if (setOpenRef.current) {
        // No bubble if settings is already open
        return;
    }

    if (currentMode === 'SLEEPING') {
       setModeAndStart('WAKING_UP');
       setSpeech({ text: "Wuwa！", expiresAt: now + 2000, top: false });
    } else if (currentMode === 'SEDENTARY_WARN' || currentMode === 'SEDENTARY_MELT') {
       setModeAndStart('ACKNOWLEDGE');
       setSpeech({ text: "^ ^", expiresAt: now + 1000, top: false });
    } else if (currentMode === 'REMINDING') {
       setModeAndStart('PATROL');
       setSpeech(null); // clears bubble
       setActiveReminder(null);
    } else { // PATROL
       setIsSettingsOpen(true);
       setSpeech({ text: "Meow！", expiresAt: now + 1500, top: false });
    }
  };

  // Force pink eyes if hovered or reminding/ack/waking up
  const forcePinkEyes = isHovered || mode === 'REMINDING' || mode === 'ACKNOWLEDGE' || mode === 'WAKING_UP';

  const handleContextMenu = (e: React.MouseEvent) => {
    e.preventDefault();
    if (mode === 'EXITING') return;
    setModeAndStart('GOODBYE');
    setSpeech(null); // Clear normal speech
  };

  const confirmExit = (e: React.MouseEvent) => {
    e.stopPropagation();
    setModeAndStart('EXITING');
    setSpeech({ text: "咪..", expiresAt: Date.now() + 2000, top: false });
    setTimeout(() => {
      onExit();
    }, 2000);
  };

  const cancelExit = (e: React.MouseEvent) => {
    e.stopPropagation();
    setModeAndStart('ACKNOWLEDGE_EXIT');
    setSpeech({ text: "^ ^", expiresAt: Date.now() + 2000, top: false });
  };

  return (
    <div 
      className="absolute bottom-0 z-40 pointer-events-auto"
      style={{ left: `calc(50% + ${posX}px)`, transform: 'translateX(-50%)', transition: mode === 'PATROL' ? 'left 0.1s linear' : 'none' }}
      onMouseEnter={handleMouseEnter}
      onMouseLeave={handleMouseLeave}
      onContextMenu={handleContextMenu}
    >
      <div className="relative flex flex-col items-center">
        
        {/* Right Click Exit Menu */}
        {mode === 'GOODBYE' && (
          <div className="absolute bottom-full mb-6 whitespace-nowrap z-50">
            {/* Square bubble without the bottom triangle pointer */}
            <div className="bg-white border-4 border-black rounded shadow-[4px_4px_0_0_#000] text-base text-black px-4 py-3 flex flex-col items-center gap-3 cursor-default pixelated">
              <span className="font-bold font-sans">和 {catName} 拜拜么？</span>
              <div className="flex gap-4">
                 <button onClick={confirmExit} className="px-5 py-1 bg-gray-800 text-white rounded hover:bg-black active:scale-95 transition-transform border border-black shadow font-sans">拜拜</button>
                 <button onClick={cancelExit} className="px-5 py-1 bg-white text-black rounded hover:bg-gray-100 active:scale-95 transition-transform border border-gray-400 shadow font-sans">不吧</button>
              </div>
            </div>
          </div>
        )}

        {/* Sleeping Zzz Bubble */}
        {showZzz && (
          <div className="absolute -top-8 -right-4 font-bold text-white drop-shadow-[0_2px_2px_rgba(0,0,0,1)] text-xl pixelated tracking-widest z-10 whitespace-nowrap">
            Zzz . . .
          </div>
        )}

        {/* Speech Bubble */}
        {speech && (
          <div className={`absolute whitespace-nowrap z-50 ${speech.top ? 'bottom-full mb-8' : 'bottom-full mb-6'}`}>
            <div className={`pixel-bubble text-base text-black px-4 py-2 animate-bounce flex items-center justify-center font-bold`}>
               {speech.text}
            </div>
          </div>
        )}

        <div onClick={handleClickWrapper} className="cursor-pointer origin-bottom transition-transform drop-shadow-xl" >
          <PixelCat 
            state={catState} 
            facing={facing} 
            scale={5} 
            hovered={forcePinkEyes}
            skin={catSkin}
          />
        </div>
      </div>
    </div>
  );
}

