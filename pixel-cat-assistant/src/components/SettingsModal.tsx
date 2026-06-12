import React, { useState } from 'react';
import { useAppStore, RecurrenceType } from '../store';
import { X, Plus, Trash2, Clock, Cat, Power, Pencil } from 'lucide-react';
import { motion, useDragControls } from 'motion/react';

export function SettingsModal() {
  const { 
    isSettingsOpen, setIsSettingsOpen, 
    catName, setCatName,
    catSkin, setCatSkin,
    reminders, addReminder, updateReminder, removeReminder, 
    sedentarySettings, setSedentarySettings 
  } = useAppStore();
  
  const [newTime, setNewTime] = useState('11:00');
  const [newDate, setNewDate] = useState('');
  const [newText, setNewText] = useState('');
  const [newRecurrence, setNewRecurrence] = useState<RecurrenceType>('once');
  const [editingId, setEditingId] = useState<string | null>(null);

  const dragControls = useDragControls();

  if (!isSettingsOpen) return null;

  const handleAdd = (e: React.FormEvent) => {
    e.preventDefault();
    if (!newText.trim() || !newTime) return;
    
    if (editingId) {
      updateReminder(editingId, {
        time: newTime,
        date: (newRecurrence === 'specific_date' || newRecurrence === 'monthly') ? newDate : undefined,
        text: newText.trim(),
        recurrence: newRecurrence,
      });
      setEditingId(null);
    } else {
      addReminder({
        time: newTime,
        date: (newRecurrence === 'specific_date' || newRecurrence === 'monthly') ? newDate : undefined,
        text: newText.trim(),
        recurrence: newRecurrence,
        enabled: true,
      });
    }
    setNewText('');
  };

  const startEdit = (r: any) => {
    setEditingId(r.id);
    setNewTime(r.time);
    setNewRecurrence(r.recurrence);
    setNewDate(r.date || '');
    setNewText(r.text);
  };

  const handleBatchDelete = () => {
    if (confirm('Delete all reminders?')) {
      reminders.forEach(r => removeReminder(r.id));
    }
  };

  return (
    <div className="fixed inset-0 z-[100] flex items-start justify-center pt-24 px-4 pointer-events-none">
      <motion.div 
        drag 
        dragControls={dragControls}
        dragListener={false}
        dragMomentum={false}
        className="bg-white rounded-lg shadow-2xl w-full max-w-sm h-[500px] min-h-[300px] max-h-[90vh] flex flex-col border-4 border-gray-900 pixelated text-gray-900 pointer-events-auto resize-y overflow-hidden"
      >
        
        {/* Fixed Header */}
        <div 
          onPointerDown={(e) => dragControls.start(e)}
          style={{ touchAction: "none" }}
          className="flex justify-between items-center p-4 pb-3 border-b-4 border-gray-900 shrink-0 cursor-move"
        >
          <h2 className="text-xl font-bold flex items-center gap-2 uppercase tracking-wide">
            <Clock className="w-5 h-5" /> Settings
          </h2>
          <button 
            onClick={() => setIsSettingsOpen(false)}
            className="p-1 hover:bg-red-100 rounded text-red-500 transition-colors"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        {/* Scrollable Content */}
        <div className="p-4 overflow-y-auto">
          {/* Global Settings */}
        <div className="mb-6 p-4 bg-green-50 border-2 border-green-200 rounded">
          <h3 className="text-sm font-bold mb-3 uppercase flex items-center gap-2">
            <Cat className="w-4 h-4"/> Cat Profile
          </h3>
          <div className="flex flex-col gap-3">
            <div className="flex items-center gap-3">
              <label className="text-sm font-bold whitespace-nowrap w-20">Cat Name:</label>
              <input 
                type="text" 
                value={catName}
                onChange={(e) => setCatName(e.target.value)}
                className="flex-1 px-3 py-1.5 border-2 border-gray-800 rounded outline-none w-full max-w-[200px]"
                placeholder="e.g. Mimi"
                maxLength={15}
              />
            </div>
            <div className="flex items-center gap-3">
              <label className="text-sm font-bold whitespace-nowrap w-20">Cat Skin:</label>
              <select
                value={catSkin}
                onChange={(e) => setCatSkin(e.target.value)}
                className="flex-1 px-3 py-1.5 border-2 border-gray-800 rounded outline-none w-full max-w-[200px]"
              >
                <option value="black">黑色 (Black)</option>
                <option value="white">白色 (White)</option>
                <option value="orange">橘色 (Orange)</option>
                <option value="grey">灰色 (Grey)</option>
                <option value="cow">奶牛色 (Cow)</option>
              </select>
            </div>
          </div>
        </div>

        {/* Sedentary Settings */}
        <div className="mb-6 flex flex-col gap-4 bg-orange-50 border-2 border-orange-200 rounded p-4">
          
          <div className="flex flex-col gap-2">
            <h3 className="text-sm font-bold uppercase flex items-center gap-2">Sedentary Tracker</h3>
            <div className="flex items-center justify-between">
              <label className="flex items-center gap-2 cursor-pointer font-bold w-fit">
                <input 
                  type="checkbox" 
                  checked={sedentarySettings.stretchEnabled}
                  onChange={(e) => setSedentarySettings({ ...sedentarySettings, stretchEnabled: e.target.checked })}
                  className="w-4 h-4 accent-orange-500 rounded-sm cursor-pointer"
                />
                <span className="text-sm">Enable</span>
              </label>
              <div className={`transition-opacity flex items-center gap-2 ${sedentarySettings.stretchEnabled ? 'opacity-100' : 'opacity-40 pointer-events-none'}`}>
                <span className="px-1.5 py-0.5 bg-red-100 rounded font-bold text-red-800 text-xs text-center whitespace-nowrap">Alert at:</span>
                <input 
                  type="number" min="1" max="240"
                  value={sedentarySettings.stretchMinutes}
                  onChange={(e) => setSedentarySettings({ ...sedentarySettings, stretchMinutes: Number(e.target.value) || 10 })}
                  className="w-12 px-1 py-1 border border-gray-800 rounded outline-none text-center text-sm"
                />
                <span className="text-xs">min</span>
              </div>
            </div>
          </div>
          
          <div className="w-full h-px bg-orange-200" />
          
          <div className="flex flex-col gap-2">
             <h3 className="text-sm font-bold flex items-center gap-2 uppercase">Sleep Tracking</h3>
             <div className="flex items-center justify-between">
               <label className="flex items-center gap-2 cursor-pointer font-bold w-fit">
                <input 
                  type="checkbox" 
                  checked={sedentarySettings.sleepEnabled}
                  onChange={(e) => setSedentarySettings({ ...sedentarySettings, sleepEnabled: e.target.checked })}
                  className="w-4 h-4 accent-orange-500 rounded-sm cursor-pointer"
                />
                <span className="text-sm">Enable</span>
              </label>
              <div className={`transition-opacity flex items-center gap-2 ${sedentarySettings.sleepEnabled ? 'opacity-100' : 'opacity-40 pointer-events-none'}`}>
                <span className="px-1.5 py-0.5 bg-blue-100 rounded font-bold text-blue-800 text-xs text-center whitespace-nowrap">Asleep at:</span>
                <input 
                  type="number" min="1" max="120"
                  value={sedentarySettings.sleepMinutes}
                  onChange={(e) => setSedentarySettings({ ...sedentarySettings, sleepMinutes: Number(e.target.value) || 5 })}
                  className="w-12 px-1 py-1 border border-gray-800 rounded outline-none text-center text-sm"
                />
                <span className="text-xs">min</span>
              </div>
            </div>
          </div>
        </div>

        {/* Reminders List */}
        <div className="mb-6">
          <div className="flex justify-between items-center mb-3">
             <h3 className="text-lg font-bold uppercase">Reminders</h3>
             {reminders.length > 0 && (
               <button onClick={handleBatchDelete} className="text-red-500 hover:text-red-700 text-sm font-bold flex items-center gap-1">
                 <Trash2 className="w-4 h-4"/> Clear All
               </button>
             )}
          </div>
          {reminders.length === 0 ? (
            <p className="text-gray-500 italic text-sm">No reminders set. Add one below!</p>
          ) : (
            <ul className="space-y-3">
              {reminders.map(r => {
                const isEnabled = r.enabled !== false;
                return (
                <li key={r.id} className={`flex items-start gap-3 p-3 border-2 rounded transition-colors ${isEnabled ? 'bg-gray-50 border-gray-300' : 'bg-gray-100 border-gray-200 opacity-60'}`}>
                  
                  <button 
                    onClick={() => updateReminder(r.id, { enabled: !isEnabled })}
                    className={`mt-1 p-1 rounded-full ${isEnabled ? 'bg-blue-100 text-blue-600' : 'bg-gray-200 text-gray-500'}`}
                    title={isEnabled ? 'Disable' : 'Enable'}
                  >
                    <Power className="w-4 h-4" />
                  </button>

                  <div className="flex-1">
                    <div className="font-bold text-base">{r.time} <span className="text-xs font-normal text-gray-600 ml-1 px-1 py-0.5 bg-gray-200 rounded">{r.recurrence === 'specific_date' || r.recurrence === 'monthly' ? r.date : r.recurrence}</span></div>
                    <div className={isEnabled ? 'text-gray-800' : 'text-gray-500 line-through'}>{r.text}</div>
                  </div>
                  
                  <button 
                    onClick={() => startEdit(r)}
                    className="p-2 text-blue-500 hover:bg-blue-100 rounded transition-colors"
                    title="Edit"
                  >
                    <Pencil className="w-5 h-5" />
                  </button>
                  <button 
                    onClick={() => removeReminder(r.id)}
                    className="p-2 text-red-500 hover:bg-red-100 rounded transition-colors"
                    title="Delete"
                  >
                    <Trash2 className="w-5 h-5" />
                  </button>
                </li>
              )})}
            </ul>
          )}
        </div>

        {/* Add Reminder Form */}
        <form onSubmit={handleAdd} className="p-4 bg-blue-50 border-2 border-blue-200 rounded shrink-0">
          <h4 className="font-bold mb-3 uppercase text-blue-900">{editingId ? 'Edit Reminder' : 'Add New Reminder'}</h4>
          <div className="grid grid-cols-2 gap-4 mb-3">
            <div>
              <label className="block text-sm mb-1 text-gray-700 font-bold">Time</label>
              <input 
                type="time" 
                value={newTime}
                onChange={e => setNewTime(e.target.value)}
                onClick={e => (e.currentTarget as any).showPicker?.()}
                required
                className="w-full px-3 py-2 border-2 border-gray-800 rounded outline-none bg-white cursor-pointer"
              />
            </div>
            <div>
              <label className="block text-sm mb-1 text-gray-700 font-bold">Repeats</label>
              <select 
                value={newRecurrence}
                onChange={e => setNewRecurrence(e.target.value as RecurrenceType)}
                className="w-full px-3 py-2 border-2 border-gray-800 rounded outline-none bg-white"
              >
                <option value="once">Once</option>
                <option value="daily">Daily</option>
                <option value="weekday">Weekdays</option>
                <option value="monthly">Monthly</option>
                <option value="specific_date">Specific Date</option>
              </select>
            </div>
          </div>
          {(newRecurrence === 'specific_date' || newRecurrence === 'monthly') && (
            <div className="mb-3">
              <label className="block text-sm mb-1 text-gray-700 font-bold">Date</label>
              <input 
                type="date" 
                value={newDate}
                onChange={e => setNewDate(e.target.value)}
                required
                className="w-full px-3 py-2 border-2 border-gray-800 rounded outline-none bg-white"
              />
            </div>
          )}
          <div className="mb-4">
            <label className="block text-sm mb-1 text-gray-700 font-bold">Message</label>
            <input 
              type="text" 
              value={newText}
              onChange={e => setNewText(e.target.value)}
              placeholder="e.g. Order food"
              required
              maxLength={50}
              className="w-full px-3 py-2 border-2 border-gray-800 rounded outline-none"
            />
          </div>
          <div className="flex gap-2">
            <button 
              type="submit"
              className="flex-1 flex items-center justify-center gap-2 py-2 bg-blue-600 hover:bg-blue-700 text-white font-bold rounded border-b-4 border-blue-900 active:border-b-0 active:translate-y-1 transition-all"
            >
              {editingId ? 'Save Reminder' : <><Plus className="w-5 h-5" /> Add</>}
            </button>
            {editingId && (
              <button 
                type="button"
                onClick={() => {
                  setEditingId(null);
                  setNewText('');
                }}
                className="flex items-center justify-center gap-2 py-2 px-4 bg-gray-500 hover:bg-gray-600 text-white font-bold rounded border-b-4 border-gray-800 active:border-b-0 active:translate-y-1 transition-all"
              >
                Cancel
              </button>
            )}
          </div>
        </form>

        </div>
      </motion.div>
    </div>
  );
}
