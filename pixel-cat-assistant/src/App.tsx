import { useState } from 'react';
import { SettingsModal } from './components/SettingsModal';
import { CatAssistant } from './components/CatAssistant';
import { AppProvider } from './store';

export default function App() {
  const [isDockVisible, setIsDockVisible] = useState(true);
  const [catExited, setCatExited] = useState(false);

  return (
    <AppProvider>
      <div className="w-full h-screen bg-slate-800 overflow-hidden relative selection:bg-orange-300">
        {/* Simulated Desktop Background */}
        <div 
          className="absolute inset-0 z-0 bg-cover bg-center opacity-80"
          style={{
            backgroundImage: 'url("https://images.unsplash.com/photo-1542487354-feaf93476caa?ixlib=rb-4.0.3&auto=format&fit=crop&w=2000&q=80")'
          }}
        />
        
        {/* MacOS top menubar simulation */}
        <div className="absolute top-0 w-full h-7 bg-white/20 backdrop-blur-md z-10 flex items-center px-4 justify-between border-b border-white/10 text-white text-sm font-sans">
          <div className="flex gap-4 font-semibold">
            <span></span>
            <span>Pixel Assistant</span>
            <span 
              className="cursor-pointer hover:text-white"
              onClick={() => setIsDockVisible(!isDockVisible)}
              title="Toggle Dock"
            >
              Dock View
            </span>
          </div>
          <div className="flex gap-4 items-center">
            <span>100%</span>
            <span>{new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}</span>
          </div>
        </div>

        <div className="relative z-20 w-full h-full pointer-events-none">
          <SettingsModal />
          
          {/* Cat Wrapper - Dynamically sits on dock or bottom of screen */}
          <div 
            className={`absolute left-0 w-full transition-all duration-500 ease-in-out ${isDockVisible ? 'bottom-[82px]' : 'bottom-0'}`}
          >
            {!catExited && (
              <CatAssistant 
                isDockVisible={isDockVisible} 
                onExit={() => setCatExited(true)} 
              />
            )}
          </div>

          {/* Simulated Mac Dock */}
          <div 
            className={`absolute left-1/2 -translate-x-1/2 transition-all duration-500 ease-in-out ${isDockVisible ? 'bottom-2 opacity-100' : '-bottom-24 opacity-0 pointer-events-none'} px-4 py-3 bg-white/20 backdrop-blur-xl rounded-2xl border border-white/30 shadow-2xl flex items-center justify-center gap-3 w-max pointer-events-auto`}
          >
            {/* Dock Icons Simulation */}
            {[...Array(6)].map((_, i) => (
              <div key={i} className="w-12 h-12 rounded-xl bg-gradient-to-tr from-white/40 to-white/10 shadow-inner border border-white/40 transition-transform hover:-translate-y-2 hover:scale-110 cursor-pointer" />
            ))}
            <div className="w-px h-10 bg-white/30 mx-2" />
            <div className="w-12 h-12 rounded-xl bg-gradient-to-tr from-slate-400 to-slate-200 shadow-inner border border-white/40 transition-transform hover:-translate-y-2 hover:scale-110 cursor-pointer flex items-center justify-center">
              🗑️
            </div>
          </div>
        </div>
      </div>
    </AppProvider>
  );
}
