module devkit.src.core.events;

import devkit.core.logger;
import std.stdio;
import std.array;
import std.string;
import std.format;
import std.algorithm;

/**
 * Event System Module
 * 
 * Provides a comprehensive event/signal system with:
 * - Event listeners and callbacks
 * - Signal/slot pattern
 * - Async event dispatching
 * - Event prioritization
 * - Multiple event types
 */

/// Event priority levels
enum EventPriority {
    CRITICAL = 0,
    HIGH = 1,
    NORMAL = 2,
    LOW = 3,
    DEFERRED = 4,
}

/// Event callback signature
alias EventCallback = void delegate(Event event);

/// Base event class
class Event {
    /// Event type identifier
    string type;
    
    /// Event source object
    Object source;
    
    /// Event timestamp
    long timestamp;
    
    /// Event priority
    EventPriority priority;
    
    /// Whether event propagation should stop
    bool propagationStopped = false;
    
    /// Custom event data
    Object data;
    
    /**
     * Constructor
     */
    this(string eventType, Object eventSource = null, EventPriority prio = EventPriority.NORMAL) {
        type = eventType;
        source = eventSource;
        priority = prio;
        timestamp = getCurrentTimeMs();
    }
    
    /**
     * Stop event propagation
     */
    void stopPropagation() {
        propagationStopped = true;
    }
    
    /**
     * Check if propagation was stopped
     */
    bool isPropagationStopped() const {
        return propagationStopped;
    }
    
    /**
     * Get event as string representation
     */
    override string toString() const {
        return format("Event[type=%s, source=%s, priority=%s, timestamp=%d]",
                     type, source ? source.classinfo.name : "null", priority.stringof, timestamp);
    }
}

/// Sensor event specific
class SensorEvent : Event {
    float x, y, z;
    float accuracy;
    string sensorType;
    
    this(string type, float px, float py, float pz, string sensor = "") {
        super(type);
        x = px;
        y = py;
        z = pz;
        sensorType = sensor;
        accuracy = 0.0f;
    }
}

/// Location event specific
class LocationEvent : Event {
    double latitude;
    double longitude;
    double altitude;
    double accuracy;
    double speed;
    
    this(double lat, double lon, double alt) {
        super("LocationChanged");
        latitude = lat;
        longitude = lon;
        altitude = alt;
    }
}

/// Network event specific
class NetworkEvent : Event {
    string status;
    bool isConnected;
    string networkType;
    
    this(string net, bool connected) {
        super("NetworkChanged");
        networkType = net;
        isConnected = connected;
        status = connected ? "Connected" : "Disconnected";
    }
}

/// Permission event specific
class PermissionEvent : Event {
    string permission;
    bool granted;
    bool permanent;
    
    this(string perm, bool isGranted) {
        super("PermissionChanged");
        permission = perm;
        granted = isGranted;
    }
}

/// Listener wrapper for event handlers
struct EventListener {
    string eventType;
    EventCallback callback;
    EventPriority priority;
    bool oneShot;
    
    this(string type, EventCallback cb, EventPriority prio = EventPriority.NORMAL, bool once = false) {
        eventType = type;
        callback = cb;
        priority = prio;
        oneShot = once;
    }
}

/**
 * Event Dispatcher (Signal/Slot pattern)
 * 
 * Centralized event system for publishing and subscribing to events
 */
class EventDispatcher {
    private static EventDispatcher _instance;
    private EventListener[] listeners;
    private Event[] eventQueue;
    private bool isDispatching = false;
    private bool enableLogging = true;
    
    private this() {}
    
    /// Get singleton instance
    static EventDispatcher getInstance() {
        if (_instance is null) {
            _instance = new EventDispatcher();
        }
        return _instance;
    }
    
    /**
     * Subscribe to event
     * 
     * Returns: Subscription ID for unsubscribing
     */
    void subscribe(string eventType, EventCallback callback, 
                   EventPriority priority = EventPriority.NORMAL) {
        auto listener = EventListener(eventType, callback, priority, false);
        listeners ~= listener;
        
        if (enableLogging) {
            Log.debug_("EventDispatcher", "Listener subscribed to event: %s", eventType);
        }
    }
    
    /**
     * Subscribe to event once (auto-unsubscribe after first event)
     */
    void subscribeOnce(string eventType, EventCallback callback, 
                      EventPriority priority = EventPriority.NORMAL) {
        auto listener = EventListener(eventType, callback, priority, true);
        listeners ~= listener;
        
        if (enableLogging) {
            Log.debug_("EventDispatcher", "One-time listener subscribed to event: %s", eventType);
        }
    }
    
    /**
     * Unsubscribe from event
     */
    void unsubscribe(string eventType, EventCallback callback) {
        EventListener[] remaining;
        
        foreach (listener; listeners) {
            if (listener.eventType == eventType && listener.callback == callback) {
                if (enableLogging) {
                    Log.debug_("EventDispatcher", "Listener unsubscribed from event: %s", eventType);
                }
            } else {
                remaining ~= listener;
            }
        }
        
        listeners = remaining;
    }
    
    /**
     * Unsubscribe all listeners for event type
     */
    void unsubscribeAll(string eventType) {
        EventListener[] remaining;
        
        foreach (listener; listeners) {
            if (listener.eventType != eventType) {
                remaining ~= listener;
            }
        }
        
        if (listeners.length != remaining.length) {
            if (enableLogging) {
                Log.debug_("EventDispatcher", "All listeners unsubscribed from event: %s", eventType);
            }
        }
        
        listeners = remaining;
    }
    
    /**
     * Dispatch event immediately
     */
    void dispatch(Event event) {
        if (enableLogging) {
            Log.debug_("EventDispatcher", "Dispatching event: %s", event.type);
        }
        
        // Sort listeners by priority
        auto sortedListeners = listeners.dup;
        import std.algorithm : sort;
        sort!((a, b) => a.priority < b.priority)(sortedListeners);
        
        // Dispatch to matching listeners
        EventListener[] remainingListeners;
        
        foreach (listener; sortedListeners) {
            if (listener.eventType == event.type || listener.eventType == "*") {
                try {
                    listener.callback(event);
                } catch (Exception e) {
                    Log.error("EventDispatcher", "Error in event callback: %s", e.msg);
                }
                
                // Keep listener unless it's one-shot
                if (!listener.oneShot) {
                    remainingListeners ~= listener;
                } else if (enableLogging) {
                    Log.debug_("EventDispatcher", "One-time listener removed after event: %s", event.type);
                }
            } else {
                remainingListeners ~= listener;
            }
            
            if (event.isPropagationStopped()) {
                remainingListeners ~= sortedListeners[$-remainingListeners.length..$];
                break;
            }
        }
        
        listeners = remainingListeners;
    }
    
    /**
     * Queue event for async dispatch
     */
    void queueEvent(Event event) {
        eventQueue ~= event;
        
        if (enableLogging) {
            Log.debug_("EventDispatcher", "Event queued for async dispatch: %s", event.type);
        }
    }
    
    /**
     * Process all queued events
     */
    void processQueue() {
        if (isDispatching) {
            return;
        }
        
        isDispatching = true;
        
        try {
            while (eventQueue.length > 0) {
                Event event = eventQueue[0];
                eventQueue = eventQueue[1..$];
                
                dispatch(event);
            }
        } finally {
            isDispatching = false;
        }
    }
    
    /**
     * Get listener count for event type
     */
    size_t getListenerCount(string eventType) {
        size_t count = 0;
        foreach (listener; listeners) {
            if (listener.eventType == eventType || listener.eventType == "*") {
                count++;
            }
        }
        return count;
    }
    
    /**
     * Clear all listeners
     */
    void clear() {
        listeners = [];
        eventQueue = [];
        
        if (enableLogging) {
            Log.debug_("EventDispatcher", "All listeners and queued events cleared");
        }
    }
    
    /**
     * Enable/disable logging
     */
    void setLogging(bool enabled) {
        enableLogging = enabled;
    }
}

/**
 * Base class for observable objects
 */
class Observable {
    protected EventDispatcher dispatcher;
    
    this() {
        dispatcher = EventDispatcher.getInstance();
    }
    
    /**
     * Notify observers of event
     */
    protected void notifyObservers(Event event) {
        dispatcher.dispatch(event);
    }
    
    /**
     * Subscribe to events from this object
     */
    void addEventListener(string eventType, EventCallback callback) {
        dispatcher.subscribe(eventType, callback);
    }
    
    /**
     * Unsubscribe from events
     */
    void removeEventListener(string eventType, EventCallback callback) {
        dispatcher.unsubscribe(eventType, callback);
    }
}

/**
 * Signal/Slot connector for typed events
 */
class Signal(EventType : Event) {
    private EventCallback[] slots;
    private string signalName;
    
    this(string name) {
        signalName = name;
    }
    
    /**
     * Connect slot to signal
     */
    void connect(EventCallback slot) {
        slots ~= slot;
        Log.debug_("Signal", "Slot connected to signal: %s", signalName);
    }
    
    /**
     * Disconnect slot from signal
     */
    void disconnect(EventCallback slot) {
        EventCallback[] remaining;
        foreach (s; slots) {
            if (s != slot) {
                remaining ~= s;
            }
        }
        slots = remaining;
        Log.debug_("Signal", "Slot disconnected from signal: %s", signalName);
    }
    
    /**
     * Emit signal with event
     */
    void emit(EventType event) {
        Log.debug_("Signal", "Signal emitted: %s", signalName);
        
        foreach (slot; slots) {
            try {
                slot(event);
            } catch (Exception e) {
                Log.error("Signal", "Error in slot: %s", e.msg);
            }
        }
    }
    
    /**
     * Get slot count
     */
    size_t getSlotCount() const {
        return slots.length;
    }
}

/**
 * Convenience event functions
 */
class Events {
    static void subscribe(string eventType, EventCallback callback) {
        EventDispatcher.getInstance().subscribe(eventType, callback);
    }
    
    static void subscribeOnce(string eventType, EventCallback callback) {
        EventDispatcher.getInstance().subscribeOnce(eventType, callback);
    }
    
    static void unsubscribe(string eventType, EventCallback callback) {
        EventDispatcher.getInstance().unsubscribe(eventType, callback);
    }
    
    static void dispatch(Event event) {
        EventDispatcher.getInstance().dispatch(event);
    }
    
    static void queue(Event event) {
        EventDispatcher.getInstance().queueEvent(event);
    }
    
    static void processQueue() {
        EventDispatcher.getInstance().processQueue();
    }
    
    static void clear() {
        EventDispatcher.getInstance().clear();
    }
}

private long getCurrentTimeMs() {
    import std.datetime;
    return Clock.currStdTime() / 10_000;
}
