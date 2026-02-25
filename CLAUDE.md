# Microsoft .NET / C# — Project Conventions

## Stack
- **Language**: C# 12+ with nullable reference types enabled (`<Nullable>enable</Nullable>`)
- **Framework**: ASP.NET Core 8+
- **ORM**: Entity Framework Core 8 (async methods only)
- **DI**: Microsoft.Extensions.DependencyInjection (built-in)
- **Build check**: `dotnet build` runs automatically on every file write via hook

## Nullable reference types
- All new code MUST compile with `#nullable enable` (or project-wide `<Nullable>enable</Nullable>`)
- Never use `null!` (null-forgiving operator) without a comment explaining why
- Prefer `string?` over `string` where null is a valid value; document non-null assumptions

## Dependency Injection
- Register services in `Program.cs` or extension methods — never use `new` for services with dependencies
- Inject via constructor; avoid property injection and service locator pattern (`IServiceProvider.GetService`)
- Use appropriate lifetimes: Singleton for stateless, Scoped for request-bound (e.g., DbContext), Transient for lightweight

## Entity Framework Core
- Always use `async` EF methods: `ToListAsync()`, `FirstOrDefaultAsync()`, `SaveChangesAsync()`
- Never call `.Result` or `.Wait()` on EF tasks — risk of deadlock
- Use `AsNoTracking()` for read-only queries
- Migrations: always review generated migrations before applying; never edit migration files after applying to shared envs

## API conventions (ASP.NET Core)
- Use `[ProducesResponseType]` attributes on all action methods
- Return `IActionResult` or typed `ActionResult<T>` — never return raw objects from controllers
- Use `[ApiController]` for automatic model validation + 400 responses
- Validate with Data Annotations or FluentValidation — never validate manually in controllers

## Error handling
- Use a global exception middleware or `UseExceptionHandler` — never swallow exceptions with empty catch blocks
- Log with `ILogger<T>` — never use `Console.Write` in production code
- Return RFC 7807 ProblemDetails for API errors

## Testing
- Use `xUnit` + `Moq` (or `NSubstitute`) for unit tests
- Use `WebApplicationFactory<Program>` for integration tests
- Test names follow: `MethodName_StateUnderTest_ExpectedBehavior`

## Do not
- Do not use `dynamic` or `object` where a typed alternative exists
- Do not disable warnings with `#pragma warning disable` without a comment
- Do not put business logic in controllers — use services / handlers
- Do not use `Thread.Sleep` — use `await Task.Delay`
- Do not commit `appsettings.Development.json` with real credentials
