using System.Diagnostics;
using OpenTelemetry.Exporter;
using OpenTelemetry.Metrics;
using OpenTelemetry.Resources;
using OpenTelemetry.Trace;
using Serilog;
using Serilog.Events;
using Serilog.Formatting.Elasticsearch;

var builder = WebApplication.CreateBuilder(args);

string endpoint = builder.Configuration["Otel:Endpoint"]!;
string serviceName = builder.Configuration["Otel:ServiceName"]!;

Log.Logger = new LoggerConfiguration()
             .MinimumLevel.Information()
             .MinimumLevel.Override("Microsoft.AspNetCore", LogEventLevel.Warning)
             .MinimumLevel.Override("Microsoft.EntityFrameworkCore.Database.Command", LogEventLevel.Warning)
             .MinimumLevel.Override("System.Net.Http.HttpClient", LogEventLevel.Warning)
             .Enrich.FromLogContext()
             .Enrich.WithMachineName()
             .Enrich.WithEnvironmentName()
             .Enrich.WithProcessId()
             .Enrich.WithThreadId()
             .WriteTo.Console(new ElasticsearchJsonFormatter())
             .WriteTo.OpenTelemetry(opts =>
             {
                 opts.Endpoint = endpoint;
                 opts.Protocol = Serilog.Sinks.OpenTelemetry.OtlpProtocol.Grpc;
                 opts.ResourceAttributes = new Dictionary<string, object>
                 {
                     ["service.name"] = serviceName
                 };
             })
             .CreateLogger();

builder.Host.UseSerilog();

builder.Services
       .AddOpenTelemetry()
       .ConfigureResource(r => r.AddService(serviceName))
       .WithTracing(tracing => tracing
                               .AddSource(serviceName)
                               .AddAspNetCoreInstrumentation(opts =>
                               {
                                   opts.RecordException = true;
                                   opts.Filter = ctx => !ctx.Request.Path.StartsWithSegments("/health")
                                                        && !ctx.Request.Path.StartsWithSegments("/metrics");
                               })
                               .AddHttpClientInstrumentation(opts => opts.RecordException = true)
                               .AddOtlpExporter(opts =>
                               {
                                   opts.Endpoint = new Uri(endpoint);
                                   opts.Protocol = OtlpExportProtocol.Grpc;
                               })
                               .SetSampler(new AlwaysOnSampler()))
       .WithMetrics(metrics => metrics
                               .AddAspNetCoreInstrumentation()
                               .AddHttpClientInstrumentation()
                               .AddRuntimeInstrumentation()
                               .AddOtlpExporter(opts =>
                               {
                                   opts.Endpoint = new Uri(endpoint);
                                   opts.Protocol = OtlpExportProtocol.Grpc;
                               }));

builder.Services.AddHttpClient("downstream",
                               client =>
                                   client.BaseAddress = new Uri("http://localhost:5118"));

var app = builder.Build();

app.MapGet("/ping",
           (ILogger<Program> logger) =>
           {
               var orderId = Activity.Current?.GetBaggageItem("order.id") ?? "-1";

               logger.LogInformation("input order id {orderId}", orderId);
               
               return Results.Ok(new
               {
                   service = serviceName,
                   status = "ok"
               });
           });

await app.RunAsync();
