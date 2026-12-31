import Toybox.Lang;
import Toybox.Position;

function startGps(callback as Method(info as Position.Info) as Void) as Void {
    // All satellite systems, with multi-band where the watch has it, for a faster and more accurate fix.
    if (Position has :hasConfigurationSupport) {
        var configs = [Position.CONFIGURATION_GPS_GLONASS_GALILEO_BEIDOU_L1_L5, Position.CONFIGURATION_GPS_GLONASS_GALILEO_BEIDOU_L1];
        for (var i = 0; i < configs.size(); i++) {
            if (Position.hasConfigurationSupport(configs[i])) {
                Position.enableLocationEvents({:acquisitionType => Position.LOCATION_CONTINUOUS, :configuration => configs[i]}, callback);
                return;
            }
        }
    }
    Position.enableLocationEvents(Position.LOCATION_CONTINUOUS, callback);
}
