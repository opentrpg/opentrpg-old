namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Measurement;

public sealed class MeasurementFactAttribute : FactAttribute
{
    public const string Variable = "RUN_MEASUREMENTS";

    public MeasurementFactAttribute()
    {
        if (Environment.GetEnvironmentVariable(Variable) != "1")
        {
            Skip = $"Set {Variable}=1 to run the realtime measurement.";
        }
    }
}
