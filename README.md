# Znuny/OTRS Unlock After Email Reply

A Znuny/OTRS event module that automatically unlocks tickets after an agent sends an email reply to a customer.

## Description

When an agent replies to a ticket via email, the ticket is typically locked to that agent. This module automatically unlocks the ticket after the email is sent, making it available to other agents in the queue.

### Behavior

| Email Type | Sender | Action |
|------------|--------|--------|
| Agent reply to customer | Agent | Unlocks ticket |
| Incoming customer email | Customer | No action |
| System notification | System | No action |

## Compatibility

- Znuny 6.x / 7.x
- OTRS 6.x
- OTOBO 10.x (may require minor adjustments)

## Installation

### File Structure

```
Kernel/
├── Config/
│   └── Files/
│       └── XML/
│           └── UnlockAfterEmail.xml
└── System/
    └── Ticket/
        └── Event/
            └── UnlockAfterEmail.pm
```

### Step 1: Copy Files

Copy the `Kernel` directory to your Znuny/OTRS installation root:

```bash
cp -r Kernel/* /opt/otrs/Kernel/
```

### Step 2: Set File Permissions

```bash
chown otrs:www-data /opt/otrs/Kernel/System/Ticket/Event/UnlockAfterEmail.pm
chown otrs:www-data /opt/otrs/Kernel/Config/Files/XML/UnlockAfterEmail.xml
chmod 644 /opt/otrs/Kernel/System/Ticket/Event/UnlockAfterEmail.pm
chmod 644 /opt/otrs/Kernel/Config/Files/XML/UnlockAfterEmail.xml
```

### Step 3: Rebuild Configuration Cache

```bash
/opt/otrs/bin/otrs.Console.pl Maint::Config::Rebuild
/opt/otrs/bin/otrs.Console.pl Maint::Cache::Delete
```

## Docker Installation

If running Znuny in Docker with mounted volumes:

### Assuming volume mount: `./volumes/config:/opt/otrs/Kernel`

```bash
# Copy module files
cp -r Kernel/* ./volumes/config/

# Rebuild cache inside container
docker exec -it <container-name> su - otrs -c '/opt/otrs/bin/otrs.Console.pl Maint::Config::Rebuild'
docker exec -it <container-name> su - otrs -c '/opt/otrs/bin/otrs.Console.pl Maint::Cache::Delete'
```

## Verification

### Check if the module is registered

```bash
bin/otrs.Console.pl Admin::Config::Read --setting-name "Ticket::EventModulePost###999-UnlockAfterEmail"
```

Expected output:

```
Setting: Ticket::EventModulePost###999-UnlockAfterEmail (YAML)
---
Event: (ArticleCreate)
Module: Kernel::System::Ticket::Event::UnlockAfterEmail
```

### Verify Perl syntax

```bash
perl -c Kernel/System/Ticket/Event/UnlockAfterEmail.pm
```

Expected output:

```
Kernel/System/Ticket/Event/UnlockAfterEmail.pm syntax OK
```

## Testing

1. Log in to Znuny as an agent
2. Open any ticket
3. Lock the ticket to yourself
4. Compose and send an email reply to the customer
5. Verify the ticket is now unlocked

## Troubleshooting

### Module not triggering

- Verify the XML configuration file is in the correct location
- Rebuild the configuration cache
- Check that the setting is valid in Admin > System Configuration

### Check system logs

```bash
tail -f /opt/otrs/var/log/TicketCounter.log
```

### Debug mode

Add logging to the module by inserting after the `Run` sub declaration:

```perl
$Kernel::OM->Get('Kernel::System::Log')->Log(
    Priority => 'notice',
    Message  => "UnlockAfterEmail: Processing TicketID $Param{Data}->{TicketID}",
);
```

## Uninstallation

1. Delete the module file:
   ```bash
   rm /opt/otrs/Kernel/System/Ticket/Event/UnlockAfterEmail.pm
   ```

2. Delete the XML configuration:
   ```bash
   rm /opt/otrs/Kernel/Config/Files/XML/UnlockAfterEmail.xml
   ```

3. Rebuild the configuration cache:
   ```bash
   /opt/otrs/bin/otrs.Console.pl Maint::Config::Rebuild
   /opt/otrs/bin/otrs.Console.pl Maint::Cache::Delete
   ```

## License

This project is licensed under the GNU Affero General Public License v3.0 - see the [LICENSE](LICENSE) file for details.

Znuny (https://www.znuny.org) is a trademark of Znuny GmbH.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request
