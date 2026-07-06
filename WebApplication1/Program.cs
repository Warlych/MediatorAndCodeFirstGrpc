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
                               .AddSource(WebApp1ActivitySource.Instance.Name)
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
                                   client.BaseAddress = new Uri("http://localhost:5297"));

var app = builder.Build();

app.MapGet("/ping",
           () =>
           {
               using var activity = WebApp1ActivitySource.Instance.StartActivity("смотрим http clientы");
               activity?.SetTag("http.method", "GET");
               activity?.SetTag("pupupu", "pupupu");
               
               activity?.SetStatus(Status.Ok);
               
               return Results.Ok(new
               {
                   service = serviceName,
                   status = "ok"
               });
           });

app.MapGet("/chain",
           async (IHttpClientFactory factory, ILogger<Program> logger) =>
           {
               using var scope = logger.BeginScope(new Dictionary<string, object>()
               {
                   ["command.name"] = "get chain",
                   ["orderId"] = Guid.NewGuid().ToString(),
               });
               
               var x = new
               {
                   OrderId = Guid.NewGuid(),
                   Goods = new List<int>()
                   {
                       1,
                       2,
                       3,
                   }
               };

               
               logger.LogInformation("My object {@object}", x);
               
               Activity.Current?.AddBaggage("order.id", Guid.NewGuid().ToString());
               using var activity = WebApp1ActivitySource.Instance.StartActivity("webapp.chain");
               
               var client = factory.CreateClient("downstream");
               
               try
               {
                   await client.GetAsync("/ping");

                   activity?.AddEvent(new ActivityEvent("client pinganulsya"));
                   
                   throw new InvalidOperationException("unlucky");
               }
               catch (Exception ex)
               {
                   activity?.SetStatus(Status.Error);
                   activity?.AddException(ex);
                   activity?.SetTag("exception.message", ex.Message);
               }

               return Results.Ok();
           });

await app.RunAsync();

public static class WebApp1ActivitySource
{
    public static readonly ActivitySource Instance = new("webapp1.activity");
}