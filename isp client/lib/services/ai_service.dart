import 'package:flutter/foundation.dart';

class AIService {
  final List<Map<String, String>> _routerKnowledge = [
    {
      'keywords': 'restart,reboot,reset',
      'response': 'To restart your router:\n\n1. Unplug the power cable from the back of the router\n2. Wait for 30 seconds\n3. Plug it back in\n4. Wait for 2-3 minutes for it to fully boot up\n\nThis often resolves connectivity issues.'
    },
    {
      'keywords': 'wifi,password,connect',
      'response': 'To change your WiFi password:\n\n1. Open a web browser and go to 192.168.1.1\n2. Log in with default username: admin, password: admin\n3. Go to Wireless Settings\n4. Find "WPA Password" or "Pre-shared Key"\n5. Enter your new password\n6. Click Apply/Save\n7. Wait for reconnection'
    },
    {
      'keywords': 'slow,speed,lag,slow internet',
      'response': 'To improve your internet speed:\n\n1. Restart your router (unplug for 30 seconds)\n2. Move closer to the router\n3. Check for interference from microwaves or wireless devices\n4. Reduce the number of connected devices\n5. Update router firmware\n6. Contact support if issues persist'
    },
    {
      'keywords': 'internet down,no internet,offline,not working',
      'response': 'Troubleshooting steps for no internet:\n\n1. Check if the WAN/Internet light is on\n2. Restart the router\n3. Check cable connections are secure\n4. Restart your modem\n5. Wait 5 minutes for reconnection\n6. If still down, contact support'
    },
    {
      'keywords': 'login,admin,access router',
      'response': 'To access your router settings:\n\n1. Open a web browser\n2. Type: 192.168.1.1 in the address bar\n3. Press Enter\n4. Default Login:\n   - Username: admin\n   - Password: admin\n5. If you changed the password, use your new password'
    },
    {
      'keywords': 'security,wpa,encryption,wifi secure',
      'response': 'To secure your WiFi:\n\n1. Go to router settings (192.168.1.1)\n2. Navigate to Wireless Security\n3. Select WPA2 or WPA3 encryption\n4. Set a strong password (12+ characters with numbers and symbols)\n5. Disable WPS if available\n6. Save and reconnect devices'
    },
    {
      'keywords': 'channel,interference,wifi quality',
      'response': 'To improve WiFi quality:\n\n1. Log into router (192.168.1.1)\n2. Go to Wireless > Channel Settings\n3. For 2.4GHz: Try channels 1, 6, or 11\n4. For 5GHz: Try auto or higher channels\n5. Use a WiFi analyzer app to find less congested channels\n6. Save and test speed'
    },
    {
      'keywords': 'port forwarding,gaming,nat',
      'response': 'To set up port forwarding:\n\n1. Log into router (192.168.1.1)\n2. Find Advanced or NAT/Port Forwarding settings\n3. Create new port forward rule:\n   - External Port: [your port]\n   - Internal Port: [same port]\n   - Internal IP: [device IP]\n   - Protocol: TCP/UDP\n4. Save changes\n\nNote: Please contact support for specific configurations'
    },
    {
      'keywords': 'ipv6,ip address,dns',
      'response': 'To configure IP and DNS settings:\n\n1. Log into router (192.168.1.1)\n2. Go to LAN or Network Settings\n3. For DNS: Try Google DNS (8.8.8.8, 8.8.4.4) or Cloudflare (1.1.1.1)\n4. For IPv6: Enable or disable based on your needs\n5. Save and restart router\n6. Contact support if you need technical guidance'
    },
    {
      'keywords': 'update,firmware,version',
      'response': 'To update your router firmware:\n\n1. Log into router (192.168.1.1)\n2. Go to Administration or System Settings\n3. Look for "Firmware Update"\n4. Click "Check for Updates"\n5. If available, click "Update Now"\n6. DO NOT RESTART during update!\n7. Wait 5-10 minutes for completion'
    },
  ];

  String getResponse(String userMessage) {
    final lowerMessage = userMessage.toLowerCase().trim();

    // Check for greetings
    if (lowerMessage.isEmpty) {
      return 'Hello! I\'m your ISP Router Assistant. I can help you with:\n\n• Troubleshooting connection issues\n• WiFi configuration and security\n• Router restarts and updates\n• Performance optimization\n\nWhat can I help you with?';
    }

    if (lowerMessage.contains('hello') ||
        lowerMessage.contains('hi') ||
        lowerMessage.contains('hey')) {
      return 'Hi there! 👋 How can I help you with your router today? You can ask about WiFi, troubleshooting, settings, or anything router-related.';
    }

    if (lowerMessage.contains('help')) {
      return 'I can help you with:\n\n📡 WiFi & Connectivity\n• Connection issues\n• WiFi password changes\n• Network troubleshooting\n\n⚙️ Settings\n• Router login & access\n• Security & encryption\n• Port forwarding\n• DNS configuration\n\n🔧 Maintenance\n• Router restart\n• Firmware updates\n• Performance optimization\n\nJust describe your issue!';
    }

    // Check knowledge base
    for (var item in _routerKnowledge) {
      final keywords = item['keywords']!.split(',');
      if (keywords.any((kw) => lowerMessage.contains(kw.trim()))) {
        return item['response'] ?? 'I\'m not sure about that. Please contact support for detailed help.';
      }
    }

    // Default response
    return 'I didn\'t fully understand that. Could you provide more details?\n\nTry asking about:\n• WiFi problems\n• Router settings\n• Connection issues\n• Speed improvement\n• Security questions\n\nOr type "help" for more options.';
  }

  Future<String> chat(String message) async {
    // Simulate a brief delay for natural feel
    await Future.delayed(const Duration(milliseconds: 500));
    return getResponse(message);
  }
}
